package com.streamhub.payment.repository;

import com.streamhub.payment.model.SubscriptionInvoice;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Flux;

@Repository
public interface SubscriptionInvoiceRepository extends ReactiveCrudRepository<SubscriptionInvoice, Long> {
    Flux<SubscriptionInvoice> findBySubscriptionId(Long subscriptionId);
}
