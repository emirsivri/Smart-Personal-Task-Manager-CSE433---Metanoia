package com.metanoia.sptm.api;

import jakarta.validation.constraints.NotBlank;

/** The body of {@code /auth/refresh} and {@code /auth/logout}. */
record RefreshTokenRequest(@NotBlank(message = "refreshToken is missing") String refreshToken) {

    /** Spring logs request bodies at debug level, so this leaves out the token. */
    @Override
    public String toString() {
        return "RefreshTokenRequest[]";
    }
}
