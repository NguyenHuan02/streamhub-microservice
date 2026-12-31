package com.streamhub.payment.repository;

import com.streamhub.payment.model.FinanceJournalLine;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import org.springframework.stereotype.Repository;
import reactor.core.publisher.Flux;

@Repository
public interface FinanceJournalLineRepository extends ReactiveCrudRepository<FinanceJournalLine, Long> {
    Flux<FinanceJournalLine> findByJournalEntryId(Long journalEntryId);
    Flux<FinanceJournalLine> findByAccountCode(String accountCode);
}
