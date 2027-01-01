package com.metanoia.sptm.identity;

/** This server has no Google client id. */
public class GoogleSignInNotConfiguredException extends RuntimeException {

    public GoogleSignInNotConfiguredException() {
        super("Google sign-in is not available on this server");
    }
}
