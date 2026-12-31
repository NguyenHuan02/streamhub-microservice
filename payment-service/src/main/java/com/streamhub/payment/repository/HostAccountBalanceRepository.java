package com.streamhub.payment.repository;

import com.streamhub.payment.model.HostAccountBalance;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Mono;

@Repository
public interface HostAccountBalanceRepository extends ReactiveCrudRepository<HostAccountBalance, Long> {
    Mono<HostAccountBalance> findByHostId(String hostId);
}
