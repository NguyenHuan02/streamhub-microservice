package com.ecomer.usermanagement.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class GoogleAuthRequest {
    /** Official Google Identity Services JWT ID Token */
    private String idToken;

    /** Official Google OAuth2 Access Token (from google.accounts.oauth2.initTokenClient / accounts.google.com) */
    private String accessToken;

    /** Direct profile fields used only in Local/Dev fallback when GOOGLE_CLIENT_ID is not yet configured */
    private String email;
    private String fullName;
    private String firstName;
    private String lastName;
    private String avatarUrl;
    private String googleSub;
}
