package com.metanoia.sptm.api;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

record RegisterRequest(
        @NotBlank(message = "Enter a name") String name,
        @NotBlank(message = "Enter a valid email address") @Email(message = "Enter a valid email address") String email,
        @NotNull(message = "Enter a password")
                @Size(min = 8, message = "The password must have at least 8 characters")
                String password) {

    /** Spring logs request bodies at debug level, so this leaves out the password. */
    @Override
    public String toString() {
        return "RegisterRequest[]";
    }
}
