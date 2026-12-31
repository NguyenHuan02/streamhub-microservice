package com.ecomer.usermanagement.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.io.Serializable;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CreateStaffRequest implements Serializable {
    private static final long serialVersionUID = 1L;

    @NotBlank(message = "Username cannot be blank")
    private String username;

    private String email;

    @NotBlank(message = "Password cannot be blank")
    private String password;


    private String firstName;
    private String lastName;
    private String phoneNumber;
    private String identityCard;
    private String address;


    @NotBlank(message = "Sub role is required (e.g. BOOKING_STAFF, FINANCE_STAFF, PROPERTY_MANAGER)")
    private String subRole;

    private Long propertyId;
    private String propertyName;
    private String permissions;
}
