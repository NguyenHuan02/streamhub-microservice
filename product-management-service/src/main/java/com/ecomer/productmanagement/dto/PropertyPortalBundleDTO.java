package com.ecomer.productmanagement.dto;

import com.ecomer.productmanagement.entity.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PropertyPortalBundleDTO {
    private List<Property> properties;
    private List<RoomType> roomTypes;
    private List<Room> rooms;
    private List<Customer> customers;
    private List<Booking> bookings;
    private List<Invoice> invoices;
    private List<ServiceItem> services;
    private List<ServiceOrder> serviceOrders;
    private List<MarketplaceListing> marketplaceListings;
    private List<LeaseContract> leases;
    private List<HousekeepingTask> housekeepingTasks;
    private List<MaintenanceTicket> maintenanceTickets;
    private List<PromotionVoucher> vouchers;
    private List<DynamicPriceRule> pricingRules;
    private List<LedgerTransaction> transactions;
    private List<Amenity> amenities;
}
