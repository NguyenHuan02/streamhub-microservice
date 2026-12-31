package com.streamhub.payment.model;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.data.annotation.Id;
import org.springframework.data.relational.core.mapping.Table;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table("partner_tax_profiles")
public class PartnerTaxProfile {
    @Id
    private Long id;
    private String hostId;
    private String legalName;
    private String entityType; // COMPANY, HOUSEHOLD, INDIVIDUAL
    private String taxCode;
    private String taxAddress;
    private String invoiceEmail;
    private String verificationStatus; // VERIFIED, PENDING_VERIFY, REJECTED
    private String bankVerificationStatus; // VERIFIED, PENDING_VERIFY
    private LocalDateTime updatedAt;
}
