package com.metanoia.sptm.api;

import com.metanoia.sptm.identity.TokenPair;
import com.metanoia.sptm.identity.UserProfile;

record AuthResponse(UserProfile user, String accessToken, String refreshToken) {

    static AuthResponse of(UserProfile user, TokenPair tokens) {
        return new AuthResponse(user, tokens.accessToken(), tokens.refreshToken());
    }

    /** Spring logs response bodies at debug level, so this leaves out the tokens. */
    @Override
    public String toString() {
        return "AuthResponse[]";
    }
}
