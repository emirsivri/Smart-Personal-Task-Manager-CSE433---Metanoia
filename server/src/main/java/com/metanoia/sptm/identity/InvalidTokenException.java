package com.metanoia.sptm.identity;

/** An access, refresh or Google ID token is malformed, expired, revoked or forged. */
public class InvalidTokenException extends RuntimeException {

    public InvalidTokenException() {
        super("The token is invalid or expired");
    }
}
