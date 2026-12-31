package com.streamhub.payment.repository;

import com.streamhub.payment.model.FeeTaxConfig;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Mono;

@Repository
public interface FeeTaxConfigRepository extends ReactiveCrudRepository<FeeTaxConfig, Long> {
    Mono<FeeTaxConfig> findByItemCodeIgnoreCase(String itemCode);
}
