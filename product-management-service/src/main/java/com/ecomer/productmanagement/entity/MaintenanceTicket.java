package com.ecomer.productmanagement.entity;

import com.fasterxml.jackson.annotation.JsonAlias;
import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@org.hibernate.annotations.SQLRestriction("(valid_flag IS NULL OR valid_flag = 1)")
@Table(name = "maintenance_tickets")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class MaintenanceTicket {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "room_number", nullable = false)
    private String roomNumber;

    @Column(name = "category")
    private String category;

    @JsonAlias({"issueDescription", "description"})
    @Column(name = "issue_title", nullable = false)
    private String issueTitle;

    @Column(nullable = false)
    private String priority; // EMERGENCY, HIGH, MEDIUM, LOW

    @Column(name = "reported_date", nullable = false)
    private String reportedDate;

    @JsonAlias({"costEstimate"})
    @Column(name = "estimated_cost")
    private BigDecimal estimatedCost;

    @Column(nullable = false)
    private String status; // PENDING, IN_PROGRESS, RESOLVED

    @Column(name = "technician_name")
    private String technicianName;

    @Column(length = 1024)
    private String notes;

    @Column(name = "agent_id")
    private Long agentId;

    @Column(name = "property_id")
    private Long propertyId;

    @Column(name = "created_at", insertable = false, updatable = false)
    private LocalDateTime createdAt;

    @JsonProperty("issueDescription")
    public String getIssueDescription() {
        return this.issueTitle;
    }

    @JsonProperty("costEstimate")
    public BigDecimal getCostEstimate() {
        return this.estimatedCost != null ? this.estimatedCost : BigDecimal.ZERO;
    }

    @Column(name = "valid_flag", columnDefinition = "integer default 1")
    @Builder.Default
    private Integer validFlag = 1; // 1 = ACTIVE, 2 = SOFT_DELETED / LOCKED

    @PrePersist
    protected void initValidFlag() {
        if (this.validFlag == null) { this.validFlag = 1; }
    }
}
