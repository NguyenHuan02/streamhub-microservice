package com.streamhub.payment.repository;

import com.streamhub.payment.model.HotelSubscription;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Flux;

@Repository
public interface HotelSubscriptionRepository extends ReactiveCrudRepository<HotelSubscription, Long> {
    Flux<HotelSubscription> findByHostId(String hostId);
    Flux<HotelSubscription> findByStatus(String status);
}
