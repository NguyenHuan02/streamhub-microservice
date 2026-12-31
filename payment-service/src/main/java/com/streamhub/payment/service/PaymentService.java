package com.streamhub.payment.service;

import com.streamhub.payment.config.RabbitMQConfig;
import com.streamhub.payment.dto.PaymentEvent;
import com.streamhub.payment.dto.PaymentRequest;
import com.streamhub.payment.dto.PaymentResponse;
import com.streamhub.payment.model.Payment;
import com.streamhub.payment.model.PaymentStatus;
import com.streamhub.payment.repository.PaymentRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.reactive.TransactionalOperator;
import reactor.core.publisher.Mono;
import reactor.core.publisher.Sinks;
import reactor.core.scheduler.Schedulers;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class PaymentService {

    private final IdempotencyService idempotencyService;
    private final PaymentRepository paymentRepository;
    private final RabbitTemplate rabbitTemplate;
    private final TransactionalOperator transactionalOperator;

    private String generateFastUuid() {
        java.util.concurrent.ThreadLocalRandom random = java.util.concurrent.ThreadLocalRandom.current();
        return new UUID(random.nextLong(), random.nextLong()).toString();
    }

    public Mono<PaymentResponse> processPayment(PaymentRequest request) {
        String methodUpper = request.getPaymentMethod() != null
                ? request.getPaymentMethod().trim().toUpperCase(java.util.Locale.ROOT)
                : "";
        if (methodUpper.equals("CASH") || methodUpper.equals("OFFLINE")
                || methodUpper.equals("PAY_AT_HOTEL") || methodUpper.equals("PAY_AT_CHECKIN")
                || methodUpper.contains("TIỀN MẶT")) {
            return Mono.error(new IllegalArgumentException(
                    "Sàn SmartStay chỉ hỗ trợ thanh toán trực tuyến (VNPAY, MoMo, VietQR, Thẻ). Không hỗ trợ thanh toán tiền mặt / offline."));
        }
        if (methodUpper.isBlank()) {
            request.setPaymentMethod("VNPAY");
        }
        String idempotencyKey = request.getIdempotencyKey();
        if (idempotencyKey == null || idempotencyKey.isBlank()) {
            idempotencyKey = generateFastUuid();
        }

        final String finalIdempotencyKey = idempotencyKey;
        final String transactionId = "TXN-" + generateFastUuid().replace("-", "").substring(0, 16).toUpperCase();

        return idempotencyService.acquireLock(finalIdempotencyKey, transactionId, Duration.ofMinutes(10))
                .flatMap(acquired -> {
                    if (Boolean.TRUE.equals(acquired)) {
                        // Create initial Payment Entity
                        Payment payment = Payment.builder()
                                .transactionId(transactionId)
                                .idempotencyKey(finalIdempotencyKey)
                                .accountId(request.getAccountId())
                                .amount(request.getAmount())
                                .currency(request.getCurrency() != null ? request.getCurrency() : "VND")
                                .status(PaymentStatus.PENDING.name())
                                .createdAt(LocalDateTime.now())
                                .updatedAt(LocalDateTime.now())
                                .build();

                        // Lưu DB trong reactive transaction — chỉ commit khi KHÔNG có lỗi.
                        // Nếu DB lỗi -> R2DBC tự rollback, giải phóng khóa idempotency và KHÔNG bắn RabbitMQ event.
                        return paymentRepository.save(payment)
                                .as(transactionalOperator::transactional)
                                .doOnSuccess(saved -> publishPaymentEvent(saved, request.getPaymentMethod()))
                                .map(saved -> PaymentResponse.builder()
                                        .transactionId(saved.getTransactionId())
                                        .idempotencyKey(saved.getIdempotencyKey())
                                        .accountId(saved.getAccountId())
                                        .amount(saved.getAmount())
                                        .currency(saved.getCurrency())
                                        .status(saved.getStatus())
                                        .message("Payment request accepted and queued for processing")
                                        .timestamp(LocalDateTime.now())
                                        .build())
                                .onErrorResume(ex -> {
                                    log.error("Payment transaction failed & rolled back for txId={}, releasing idempotency lock: {}",
                                            transactionId, ex.getMessage(), ex);
                                    return idempotencyService.releaseLock(finalIdempotencyKey)
                                            .then(Mono.error(ex));
                                });
                    } else {
                        // Idempotent Duplicate Request detected
                        return paymentRepository.findByIdempotencyKey(finalIdempotencyKey)
                                .map(existing -> PaymentResponse.builder()
                                        .transactionId(existing.getTransactionId())
                                        .idempotencyKey(existing.getIdempotencyKey())
                                        .accountId(existing.getAccountId())
                                        .amount(existing.getAmount())
                                        .currency(existing.getCurrency())
                                        .status(PaymentStatus.DUPLICATE.name())
                                        .message("Duplicate request detected (Idempotency key match)")
                                        .timestamp(LocalDateTime.now())
                                        .build())
                                .defaultIfEmpty(PaymentResponse.builder()
                                        .transactionId(transactionId)
                                        .idempotencyKey(finalIdempotencyKey)
                                        .status(PaymentStatus.DUPLICATE.name())
                                        .message("Duplicate transaction currently processing")
                                        .timestamp(LocalDateTime.now())
                                        .build());
                    }
                });
    }

    private final Sinks.Many<PaymentEvent> eventSink = Sinks.many().multicast().onBackpressureBuffer(200000);

    @jakarta.annotation.PostConstruct
    public void initQueueProcessor() {
        eventSink.asFlux()
                .publishOn(Schedulers.boundedElastic())
                .subscribe(event -> {
                    try {
                        rabbitTemplate.convertAndSend(RabbitMQConfig.PAYMENT_EXCHANGE, RabbitMQConfig.PAYMENT_ROUTING_KEY, event);
                    } catch (Exception e) {
                        log.error("Error publishing event to RabbitMQ", e);
                    }
                });
    }

    private void publishPaymentEvent(Payment payment, String paymentMethod) {
        PaymentEvent event = PaymentEvent.builder()
                .transactionId(payment.getTransactionId())
                .idempotencyKey(payment.getIdempotencyKey())
                .accountId(payment.getAccountId())
                .amount(payment.getAmount())
                .currency(payment.getCurrency())
                .paymentMethod(paymentMethod)
                .build();
        eventSink.tryEmitNext(event);
    }

    @Transactional(readOnly = true)
    public Mono<PaymentResponse> getPaymentStatus(String transactionId) {
        return paymentRepository.findByTransactionId(transactionId)
                .map(payment -> PaymentResponse.builder()
                        .transactionId(payment.getTransactionId())
                        .idempotencyKey(payment.getIdempotencyKey())
                        .accountId(payment.getAccountId())
                        .amount(payment.getAmount())
                        .currency(payment.getCurrency())
                        .status(payment.getStatus())
                        .message("Payment details fetched successfully")
                        .timestamp(LocalDateTime.now())
                        .build());
    }
}
