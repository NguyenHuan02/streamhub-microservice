package com.streamhub.payment.repository;

import com.streamhub.payment.model.TaxRule;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Flux;

@Repository
public interface TaxRuleRepository extends ReactiveCrudRepository<TaxRule, Long> {
    Flux<TaxRule> findByStatus(String status);
    Flux<TaxRule> findByApplicableServiceAndStatus(String applicableService, String status);
}
