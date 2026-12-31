package com.streamhub.payment.model;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.data.annotation.Id;
import org.springframework.data.relational.core.mapping.Table;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table("payments")
public class Payment {

    @Id
    private Long id;
    private String transactionId;
    private String idempotencyKey;
    private String accountId;
    private BigDecimal amount;
    private String currency;
    private String status;
    private String gatewayReference;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
