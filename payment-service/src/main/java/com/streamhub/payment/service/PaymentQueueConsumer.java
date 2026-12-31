package com.streamhub.payment.service;

import com.streamhub.payment.config.RabbitMQConfig;
import com.streamhub.payment.dto.PaymentEvent;
import com.streamhub.payment.model.PaymentStatus;
import com.streamhub.payment.repository.PaymentRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.annotation.RabbitListener;
import org.springframework.stereotype.Service;
import org.springframework.transaction.reactive.TransactionalOperator;

import java.time.LocalDateTime;
import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
@org.springframework.boot.autoconfigure.condition.ConditionalOnProperty(name = "payment.rabbitmq.enabled", havingValue = "true", matchIfMissing = false)
public class PaymentQueueConsumer {

    private final PaymentRepository paymentRepository;
    private final TransactionalOperator transactionalOperator;

    @RabbitListener(queues = RabbitMQConfig.PAYMENT_QUEUE)
    public void consumePaymentEvent(PaymentEvent event) {
        log.info("Processing async payment event for transactionId: {}", event.getTransactionId());

        // Thực thi đồng bộ trong Reactive Transaction: nếu lỗi sẽ rollback DB và ném exception
        paymentRepository.findByTransactionId(event.getTransactionId())
                .flatMap(payment -> {
                    String gatewayRef = "GW-REF-" + UUID.randomUUID().toString().substring(0, 8);
                    payment.setStatus(PaymentStatus.SUCCESS.name());
                    payment.setGatewayReference(gatewayRef);
                    payment.setUpdatedAt(LocalDateTime.now());
                    return paymentRepository.save(payment);
                })
                .as(transactionalOperator::transactional)
                .doOnSuccess(updated -> log.info("Payment SUCCESS & committed for transactionId: {}", event.getTransactionId()))
                .doOnError(err -> log.error("Payment failed & rolled back for transactionId: {}", event.getTransactionId(), err))
                .block();
    }
}
