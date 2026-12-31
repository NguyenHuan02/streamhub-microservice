package com.ecomer.productmanagement.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * Storefront booking request by RoomType (or Listing) + date range.
 * Backend automatically allocates a real available physical Room and prevents double-booking.
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class RoomTypeBookingRequestDTO {
    private Long listingId;
    private Long roomTypeId;
    private Long propertyId;

    private Long customerId;
    private String customerName;
    private String customerPhone;
    private String customerEmail;
    private String customerIdentity;

    private String bookingType; // DAILY | MONTHLY
    private LocalDate checkInDate;
    private LocalDate checkOutDate;
    private String checkInTime;   // Optional HH:mm (defaults to property's standard check-in time)
    private String checkOutTime;  // Optional HH:mm (defaults to property's standard check-out time)
    private Integer nightsCount;

    private BigDecimal basePrice;
    private BigDecimal originalStayAmount;
    private String voucherCode;
    private BigDecimal discountAmount;
    private String pricingBreakdown;
    private BigDecimal totalAmount;
    private BigDecimal deposit;
    private String paymentMethod; // ONLINE ONLY: VNPAY | MOMO | BANK_TRANSFER | CREDIT_CARD
    private String notes;
}
