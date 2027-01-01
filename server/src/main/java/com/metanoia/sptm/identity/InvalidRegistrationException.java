package com.metanoia.sptm.identity;

/** The name, email address or password of a new account is not acceptable. The message can be shown to the user. */
public class InvalidRegistrationException extends RuntimeException {

    public InvalidRegistrationException(String message) {
        super(message);
    }
}
