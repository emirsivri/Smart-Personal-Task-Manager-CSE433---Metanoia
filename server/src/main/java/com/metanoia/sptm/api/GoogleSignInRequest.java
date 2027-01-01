package com.metanoia.sptm.api;

import jakarta.validation.constraints.NotBlank;

record GoogleSignInRequest(@NotBlank(message = "idToken is missing") String idToken) {

    /** Spring logs request bodies at debug level, so this leaves out the token. */
    @Override
    public String toString() {
        return "GoogleSignInRequest[]";
    }
}
