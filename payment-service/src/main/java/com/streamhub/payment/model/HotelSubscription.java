package com.streamhub.payment.model;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.data.annotation.Id;
import org.springframework.data.relational.core.mapping.Table;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table("hotel_subscriptions")
public class HotelSubscription {
    @Id
    private Long id;
    private String subscriptionCode;
    private String hostId;
    private String hostName;
    private String planCode;
    private String planName;
    private BigDecimal monthlyPrice;
    private String currency;
    private String status; // TRIAL, ACTIVE, RENEWAL_DUE, PAST_DUE, GRACE_PERIOD, SUSPENDED, CANCELLED
    private LocalDate currentPeriodStart;
    private LocalDate currentPeriodEnd;
    private Boolean autoRenew;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
