package com.streamhub.payment.repository;

import com.streamhub.payment.model.FinanceAccount;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Mono;

@Repository
public interface FinanceAccountRepository extends ReactiveCrudRepository<FinanceAccount, Long> {
    Mono<FinanceAccount> findByAccountCode(String accountCode);
}
