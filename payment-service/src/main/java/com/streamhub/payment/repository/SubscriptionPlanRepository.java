package com.streamhub.payment.repository;

import com.streamhub.payment.model.SubscriptionPlan;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Mono;

@Repository
public interface SubscriptionPlanRepository extends ReactiveCrudRepository<SubscriptionPlan, Long> {
    Mono<SubscriptionPlan> findByPlanCode(String planCode);
}
