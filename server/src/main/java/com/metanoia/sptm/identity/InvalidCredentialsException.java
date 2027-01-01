package com.metanoia.sptm.identity;

/** The login failed. Deliberately does not say whether there is such an account. */
public class InvalidCredentialsException extends RuntimeException {

    public InvalidCredentialsException() {
        super("The email address or password is wrong");
    }
}
