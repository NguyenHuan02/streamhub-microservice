package com.streamhub.payment.repository;

import com.streamhub.payment.model.FinanceRefund;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

@Repository
public interface FinanceRefundRepository extends ReactiveCrudRepository<FinanceRefund, Long> {
    Flux<FinanceRefund> findByPaymentId(Long paymentId);
    Mono<FinanceRefund> findByIdempotencyKey(String idempotencyKey);
}
