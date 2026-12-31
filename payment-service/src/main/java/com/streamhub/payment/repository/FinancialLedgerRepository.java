package com.streamhub.payment.repository;

import com.streamhub.payment.model.FinancialLedger;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

@Repository
public interface FinancialLedgerRepository extends ReactiveCrudRepository<FinancialLedger, Long> {
    Flux<FinancialLedger> findByHostId(String hostId);
    Flux<FinancialLedger> findByBookingId(String bookingId);
    Mono<FinancialLedger> findByTransactionId(String transactionId);
}
