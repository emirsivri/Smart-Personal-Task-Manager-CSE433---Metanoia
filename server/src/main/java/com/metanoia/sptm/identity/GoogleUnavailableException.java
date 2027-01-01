package com.metanoia.sptm.identity;

/** The keys of Google could not be loaded, so nothing is known about the token. */
public class GoogleUnavailableException extends RuntimeException {

    public GoogleUnavailableException() {
        super("Google cannot be reached at the moment");
    }
}
