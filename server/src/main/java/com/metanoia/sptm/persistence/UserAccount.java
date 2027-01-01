package com.metanoia.sptm.persistence;

import java.time.Instant;
import java.util.UUID;

/**
 * What IdentityService needs to know about an account.
 *
 * @param passwordHash null for accounts that only sign in with Google
 * @param lockedUntil null unless too many logins failed
 */
public record UserAccount(
        UUID id,
        String name,
        String email,
        String passwordHash,
        AuthProvider authProvider,
        int failedLoginAttempts,
        Instant lockedUntil) {

    public enum AuthProvider {
        LOCAL,
        GOOGLE
    }

    @Override
    public String toString() {
        return "UserAccount[" + id + "]";
    }
}
