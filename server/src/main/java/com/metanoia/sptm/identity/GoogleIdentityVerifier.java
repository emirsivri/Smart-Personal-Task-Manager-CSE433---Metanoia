package com.metanoia.sptm.identity;

/** Checks the ID tokens that clients receive from Google. */
public interface GoogleIdentityVerifier {

    /**
     * @throws InvalidTokenException if the token is not a valid one for this application
     * @throws GoogleSignInNotConfiguredException if the server has no Google client id
     * @throws GoogleUnavailableException if the token cannot be checked at the moment
     */
    VerifiedGoogleIdentity verify(String idToken);
}
