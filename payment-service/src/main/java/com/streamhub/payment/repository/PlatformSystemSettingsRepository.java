package com.streamhub.payment.repository;

import com.streamhub.payment.model.PlatformSystemSettings;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

@Repository
public interface PlatformSystemSettingsRepository extends ReactiveCrudRepository<PlatformSystemSettings, Long> {
    Mono<PlatformSystemSettings> findFirstByStatusFlagOrderByVersionDesc(Integer statusFlag);
    Flux<PlatformSystemSettings> findAllByOrderByVersionDesc();
}
