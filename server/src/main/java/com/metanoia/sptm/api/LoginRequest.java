package com.metanoia.sptm.api;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

record LoginRequest(
        @NotBlank(message = "Enter a valid email address") @Email(message = "Enter a valid email address") String email,
        @NotBlank(message = "Enter a password") String password) {

    /** Spring logs request bodies at debug level, so this leaves out the password. */
    @Override
    public String toString() {
        return "LoginRequest[]";
    }
}
