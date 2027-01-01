package com.metanoia.sptm.identity;

/** The credentials of a signed-in client. */
public record TokenPair(String accessToken, String refreshToken) {

    @Override
    public String toString() {
        return "TokenPair[]";
    }
}
