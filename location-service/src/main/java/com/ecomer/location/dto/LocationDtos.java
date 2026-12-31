package com.ecomer.location.dto;

import lombok.*;

import java.time.LocalDateTime;
import java.util.List;

public class LocationDtos {

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ProvinceDTO {
        private String code;
        private String countryCode;
        private String name;
        private String nameEn;
        private String fullName;
        private String fullNameEn;
        private String codeName;
        private String administrativeUnit;
        private String postcodePrefix;
        private String defaultPostcode;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class WardDTO {
        private String code;
        private String countryCode;
        private String provinceCode;
        private String provinceName;
        private String provinceFullName;
        private String name;
        private String nameEn;
        private String fullName;
        private String fullNameEn;
        private String codeName;
        private String administrativeUnit;
        private String postcode;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class HamletDTO {
        private Long id;
        private String code;
        private String countryCode;
        private String wardCode;
        private String wardFullName;
        private String provinceCode;
        private String provinceFullName;
        private String name;
        private String hamletType;
        private String fullName;
        private String postcode;
    }

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class CreateHamletRequest {
        private String wardCode;
        private String name;
        private String hamletType;
        private String postcode;
    }

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class FormatAddressRequest {
        private String streetDetail;
        private Long hamletId;
        private String hamletName;
        private String wardCode;
        private String provinceCode;
        private boolean includePostcode = true;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class FormattedAddressResponse {
        private String fullAddress;
        private String streetDetail;
        private String hamlet;
        private String ward;
        private String province;
        private String postcode;
        private String wardCode;
        private String provinceCode;
        private String countryCode;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class UnifiedSearchResponse {
        private String query;
        private List<ProvinceDTO> provinces;
        private List<WardDTO> wards;
        private List<HamletDTO> hamlets;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class PostcodeLookupResponse {
        private String postcode;
        private List<ProvinceDTO> provinces;
        private List<WardDTO> wards;
        private List<HamletDTO> hamlets;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class StatsResponse {
        private String service;
        private String countryCode;
        private long provincesCount;
        private long wardsCount;
        private long hamletsCount;
        private String datasetVersion;
        private String latestDecree;
        private LocalDateTime lastSyncedAt;
        private String lastSyncSource;
        private String structure;
    }
}
