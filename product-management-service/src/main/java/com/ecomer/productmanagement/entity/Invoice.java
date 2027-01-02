package com.ecomer.productmanagement.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "invoices")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Invoice {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "booking_id")
    private Long bookingId;

    @Column(name = "room_id", nullable = false)
    private Long roomId;

    @Column(name = "room_number")
    private String roomNumber;

    @Column(name = "customer_id", nullable = false)
    private Long customerId;

    @Column(name = "customer_name")
    private String customerName;

    @Column(name = "billing_month", nullable = false)
    private String billingMonth;

    // Chi tiết tiền phòng & chính sách giá
    @Column(name = "base_price")
    private BigDecimal basePrice; // Giá niêm yết/ngày thường

    @Column(name = "weekend_price")
    private BigDecimal weekendPrice; // Giá cuối tuần

    @Column(name = "holiday_surcharge_percent")
    private Integer holidaySurchargePercent; // % phụ thu lễ

    @Column(name = "nights_count")
    private Integer nightsCount; // Số đêm ở

    @Column(name = "room_charge", nullable = false)
    private BigDecimal roomCharge; // Tổng tiền phòng trước voucher

    // Chi tiết Voucher & Chiết khấu
    @Column(name = "voucher_id")
    private Long voucherId;

    @Column(name = "voucher_code")
    private String voucherCode;

    @Column(name = "discount_amount")
    private BigDecimal discountAmount;

    // Chi tiết phân rã từng ngày lưu trú (JSON format)
    @Column(name = "pricing_breakdown", columnDefinition = "TEXT")
    private String pricingBreakdown;

    // Chi tiết Dịch vụ / Minibar
    @Column(name = "service_orders_summary", columnDefinition = "TEXT")
    private String serviceOrdersSummary; // Tóm tắt các món dịch vụ đã dùng

    @Column(name = "service_fee")
    private BigDecimal serviceFee; // Tổng tiền dịch vụ / minibar

    // Điện, Nước & Tiện ích (dành cho thuê dài hạn / tháng)
    @Column(name = "old_electric_reading")
    private Integer oldElectricReading;

    @Column(name = "new_electric_reading")
    private Integer newElectricReading;

    @Column(name = "electric_cost")
    private BigDecimal electricCost;

    @Column(name = "old_water_reading")
    private Integer oldWaterReading;

    @Column(name = "new_water_reading")
    private Integer newWaterReading;

    @Column(name = "water_cost")
    private BigDecimal waterCost;

    // Đặt cọc & Tổng thanh toán
    @Column(name = "deposit_deducted")
    private BigDecimal depositDeducted;

    @Column(name = "total_amount", nullable = false)
    private BigDecimal totalAmount; // Tổng tiền thanh toán cuối cùng

    @Column(name = "payment_method")
    private String paymentMethod; // CASH, BANK_TRANSFER, CREDIT_CARD

    @Column(name = "payment_note")
    private String paymentNote;

    private String status; // UNPAID, PAID, OVERDUE

    @Column(name = "due_date")
    private LocalDate dueDate;

    @Column(name = "agent_id")
    private Long agentId;

    @Column(name = "property_id")
    private Long propertyId;

    @Column(name = "created_by_user")
    private String createdByUser;

    @Column(name = "updated_by_user")
    private String updatedByUser;

    @Column(name = "receipt_number", length = 64)
    private String receiptNumber;

    @Column(name = "receipt_file_name", length = 255, unique = true)
    private String receiptFileName;

    @Column(name = "receipt_file_path", length = 512)
    private String receiptFilePath;

    @Column(name = "receipt_archived_at")
    private LocalDateTime receiptArchivedAt;

    @Column(name = "created_at", insertable = false, updatable = false)
    private LocalDateTime createdAt;
}
