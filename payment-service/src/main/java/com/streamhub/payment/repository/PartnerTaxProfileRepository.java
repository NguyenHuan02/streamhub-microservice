package com.streamhub.payment.repository;

import com.streamhub.payment.model.PartnerTaxProfile;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Mono;

@Repository
public interface PartnerTaxProfileRepository extends ReactiveCrudRepository<PartnerTaxProfile, Long> {
    Mono<PartnerTaxProfile> findByHostId(String hostId);
}
