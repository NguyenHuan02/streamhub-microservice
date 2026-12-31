package com.streamhub.payment.repository;

import com.streamhub.payment.model.FinanceJournalEntry;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Flux;

@Repository
public interface FinanceJournalEntryRepository extends ReactiveCrudRepository<FinanceJournalEntry, Long> {
    Flux<FinanceJournalEntry> findByStatus(String status);
}
