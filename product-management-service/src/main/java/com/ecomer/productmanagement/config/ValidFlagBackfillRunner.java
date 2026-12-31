package com.ecomer.productmanagement.config;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

import java.util.List;

/**
 * Ensures all existing rows in core tables have valid_flag = 1 (ACTIVE) on startup.
 * Soft-deleted rows carry valid_flag = 2 and are never overwritten.
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class ValidFlagBackfillRunner implements CommandLineRunner {

    private final JdbcTemplate jdbcTemplate;

    private static final List<String> CORE_TABLES = List.of(
            "properties",
            "room_types",
            "rooms",
            "marketplace_listings",
            "bookings",
            "customers",
            "service_items",
            "service_orders",
            "promotion_vouchers",
            "dynamic_price_rules",
            "ledger_transactions",
            "lease_contracts",
            "housekeeping_tasks",
            "maintenance_tickets",
            "amenities",
            "cms_banners",
            "property_reviews"
    );

    @Override
    public void run(String... args) {
        int totalUpdated = 0;
        for (String table : CORE_TABLES) {
            try {
                int updated = jdbcTemplate.update("UPDATE " + table + " SET valid_flag = 1 WHERE valid_flag IS NULL");
                totalUpdated += updated;
            } catch (Exception ex) {
                log.debug("[VALID-FLAG] Backfill skipped for {}: {}", table, ex.getMessage());
            }
        }
        if (totalUpdated > 0) {
            log.info("[VALID-FLAG] Backfilled valid_flag=1 across {} existing core records.", totalUpdated);
        }
    }
}
