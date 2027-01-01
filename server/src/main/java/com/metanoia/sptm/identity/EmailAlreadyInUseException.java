package com.metanoia.sptm.identity;

/** There is already an account with this email address. */
public class EmailAlreadyInUseException extends RuntimeException {

    public EmailAlreadyInUseException() {
        super("This email address is already in use");
    }
}
