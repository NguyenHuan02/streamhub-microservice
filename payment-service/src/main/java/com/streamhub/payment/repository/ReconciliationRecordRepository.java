package com.streamhub.payment.repository;

import com.streamhub.payment.model.ReconciliationRecord;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Mono;

@Repository
public interface ReconciliationRecordRepository extends ReactiveCrudRepository<ReconciliationRecord, Long> {
    Mono<ReconciliationRecord> findByReconciliationCode(String code);
}
