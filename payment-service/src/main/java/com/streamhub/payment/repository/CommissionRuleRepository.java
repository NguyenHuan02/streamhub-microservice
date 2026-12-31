package com.streamhub.payment.repository;

import com.streamhub.payment.model.CommissionRule;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Flux;

@Repository
public interface CommissionRuleRepository extends ReactiveCrudRepository<CommissionRule, Long> {
    Flux<CommissionRule> findByStatus(String status);
}
