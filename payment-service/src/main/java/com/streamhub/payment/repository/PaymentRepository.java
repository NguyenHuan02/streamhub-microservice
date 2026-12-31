package com.streamhub.payment.repository;

import com.streamhub.payment.model.Payment;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Mono;

@Repository
public interface PaymentRepository extends ReactiveCrudRepository<Payment, Long> {
    Mono<Payment> findByIdempotencyKey(String idempotencyKey);
    Mono<Payment> findByTransactionId(String transactionId);
}
