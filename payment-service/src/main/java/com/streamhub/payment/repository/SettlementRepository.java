package com.streamhub.payment.repository;

import com.streamhub.payment.model.Settlement;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

@Repository
public interface SettlementRepository extends ReactiveCrudRepository<Settlement, Long> {
    Flux<Settlement> findByHostId(String hostId);
    Flux<Settlement> findByStatus(String status);
    Mono<Settlement> findBySettlementCode(String settlementCode);
}
