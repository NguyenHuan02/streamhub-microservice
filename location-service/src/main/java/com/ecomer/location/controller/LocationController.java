package com.ecomer.location.controller;

import com.ecomer.location.dto.LocationDtos.*;
import com.ecomer.location.entity.LocationSyncLog;
import com.ecomer.location.service.LocationService;
import com.ecomer.location.service.LocationSyncService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * 100% Public REST API for Location & Postal Code lookups/updates.
 * No authentication or authorization required.
 */
@RestController
@RequestMapping("/locations")
@RequiredArgsConstructor
@Tag(name = "Location & Postal Code API", description = "Public API for administrative divisions (Province -> Ward -> Hamlet) & National Postal Codes — No authentication required")
public class LocationController {

    private final LocationService locationService;
    private final LocationSyncService syncService;

    @GetMapping("/stats")
    @Operation(summary = "Service & dataset statistics")
    public ResponseEntity<StatsResponse> getStats() {
        return ResponseEntity.ok(locationService.getStats());
    }

    @GetMapping("/provinces")
    @Operation(summary = "List provinces/cities (accent-insensitive ?q= search)")
    public ResponseEntity<List<ProvinceDTO>> listProvinces(@RequestParam(required = false) String q) {
        return ResponseEntity.ok(locationService.listProvinces(q));
    }

    @GetMapping("/provinces/{code}")
    @Operation(summary = "Get province/city detail by code")
    public ResponseEntity<ProvinceDTO> getProvince(@PathVariable String code) {
        return ResponseEntity.ok(locationService.getProvince(code));
    }

    @GetMapping("/provinces/{provinceCode}/wards")
    @Operation(summary = "List wards/communes in a province with 5-digit postcodes")
    public ResponseEntity<List<WardDTO>> listWardsByProvince(
            @PathVariable String provinceCode,
            @RequestParam(required = false) String q) {
        return ResponseEntity.ok(locationService.listWardsByProvince(provinceCode, q));
    }

    @GetMapping("/wards/{wardCode}")
    @Operation(summary = "Get ward/commune detail with province & postcode")
    public ResponseEntity<WardDTO> getWard(@PathVariable String wardCode) {
        return ResponseEntity.ok(locationService.getWard(wardCode));
    }

    @GetMapping("/wards/{wardCode}/hamlets")
    @Operation(summary = "List hamlets/villages/neighborhood groups in a ward")
    public ResponseEntity<List<HamletDTO>> listHamletsByWard(
            @PathVariable String wardCode,
            @RequestParam(required = false) String q) {
        return ResponseEntity.ok(locationService.listHamletsByWard(wardCode, q));
    }

    @PostMapping("/hamlets")
    @Operation(summary = "Create a hamlet/neighborhood under a ward (auto-inherits postcode if omitted)")
    public ResponseEntity<HamletDTO> createHamlet(@RequestBody CreateHamletRequest req) {
        return ResponseEntity.status(HttpStatus.CREATED).body(locationService.createHamlet(req));
    }

    @PostMapping("/hamlets/batch")
    @Operation(summary = "Batch-create hamlets/neighborhoods")
    public ResponseEntity<List<HamletDTO>> createHamletsBatch(@RequestBody List<CreateHamletRequest> requests) {
        return ResponseEntity.status(HttpStatus.CREATED).body(locationService.createHamletsBatch(requests));
    }

    @PutMapping("/hamlets/{id}")
    @Operation(summary = "Update a hamlet/neighborhood")
    public ResponseEntity<HamletDTO> updateHamlet(@PathVariable Long id, @RequestBody CreateHamletRequest req) {
        return ResponseEntity.ok(locationService.updateHamlet(id, req));
    }

    @DeleteMapping("/hamlets/{id}")
    @Operation(summary = "Delete a hamlet/neighborhood")
    public ResponseEntity<Map<String, Object>> deleteHamlet(@PathVariable Long id) {
        locationService.deleteHamlet(id);
        return ResponseEntity.ok(Map.of("deleted", true, "id", id));
    }

    @GetMapping("/postcode/{postcode}")
    @Operation(summary = "Reverse-lookup locations by postal code (2-5 digits)")
    public ResponseEntity<PostcodeLookupResponse> lookupByPostcode(@PathVariable String postcode) {
        return ResponseEntity.ok(locationService.lookupByPostcode(postcode));
    }

    @GetMapping("/search")
    @Operation(summary = "Unified accent-insensitive search across provinces, wards, hamlets & postcodes")
    public ResponseEntity<UnifiedSearchResponse> searchAll(
            @RequestParam String q,
            @RequestParam(defaultValue = "20") int limit) {
        return ResponseEntity.ok(locationService.searchAll(q, limit));
    }

    @PostMapping("/format")
    @Operation(summary = "Format a standardized full address string with postal code")
    public ResponseEntity<FormattedAddressResponse> formatAddress(@RequestBody FormatAddressRequest req) {
        return ResponseEntity.ok(locationService.formatAddress(req));
    }

    @PostMapping("/sync")
    @Operation(summary = "Sync latest administrative & postcode dataset (source=GITHUB or LOCAL)")
    public ResponseEntity<LocationSyncLog> syncData(@RequestParam(defaultValue = "GITHUB") String source) {
        LocationSyncLog result = "LOCAL".equalsIgnoreCase(source)
                ? syncService.syncFromLocalBundle()
                : syncService.syncFromGitHub();
        return ResponseEntity.ok(result);
    }

    @GetMapping("/sync/logs")
    @Operation(summary = "Get dataset synchronization history")
    public ResponseEntity<List<LocationSyncLog>> getSyncLogs() {
        return ResponseEntity.ok(locationService.getSyncLogs());
    }
}
