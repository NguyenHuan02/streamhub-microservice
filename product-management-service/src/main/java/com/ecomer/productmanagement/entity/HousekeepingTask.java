package com.ecomer.productmanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@org.hibernate.annotations.SQLRestriction("(valid_flag IS NULL OR valid_flag = 1)")
@Table(name = "housekeeping_tasks")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class HousekeepingTask {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "room_id")
    private Long roomId;

    @Column(name = "room_number", nullable = false)
    private String roomNumber;

    @Column(name = "task_type", nullable = false)
    private String taskType; // CHECK_OUT_CLEANING, DAILY_CLEANING, LINEN_CHANGE, DEEP_CLEANING

    @Column(name = "assigned_staff")
    private String assignedStaff;

    @Column(nullable = false)
    private String priority; // URGENT, HIGH, NORMAL

    @Column(nullable = false)
    private String status; // PENDING, IN_PROGRESS, COMPLETED

    @Column(length = 1024)
    private String notes;

    @Column(name = "property_id")
    private Long propertyId;

    @Column(name = "agent_id")
    private Long agentId;

    @Column(name = "created_at")
    private LocalDateTime createdAt;

    @Column(name = "completed_at")
    private LocalDateTime completedAt;

    @Column(name = "valid_flag", columnDefinition = "integer default 1")
    @Builder.Default
    private Integer validFlag = 1; // 1 = ACTIVE, 2 = SOFT_DELETED / LOCKED

    @PrePersist
    protected void onCreate() {
        if (this.validFlag == null) { this.validFlag = 1; }
        if (this.createdAt == null) {
            this.createdAt = LocalDateTime.now();
        }
        if (this.status == null || this.status.isBlank()) {
            this.status = "PENDING";
        }
        if (this.priority == null || this.priority.isBlank()) {
            this.priority = "NORMAL";
        }
        if (this.taskType == null || this.taskType.isBlank()) {
            this.taskType = "DAILY_CLEANING";
        }
    }
}
