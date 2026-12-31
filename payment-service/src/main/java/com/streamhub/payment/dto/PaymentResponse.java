package com.streamhub.payment.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PaymentResponse {
    private String transactionId;
    private String idempotencyKey;
    private String accountId;
    private BigDecimal amount;
    private String currency;
    private String status;
    private String message;
    private LocalDateTime timestamp;
}
