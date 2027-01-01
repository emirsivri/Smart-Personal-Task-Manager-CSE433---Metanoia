package com.metanoia.sptm.identity;

/**
 * Who signed in with Google.
 *
 * @param subject the permanent id of the Google account
 * @param email an address that Google has verified
 */
public record VerifiedGoogleIdentity(String subject, String email, String name) {
}
