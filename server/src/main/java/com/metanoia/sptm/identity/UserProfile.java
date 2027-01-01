package com.metanoia.sptm.identity;

import com.metanoia.sptm.persistence.UserAccount;
import java.util.UUID;

/**
 * The part of an account that may leave IdentityService.
 *
 * @param authProvider {@code LOCAL} or {@code GOOGLE}
 */
public record UserProfile(UUID id, String name, String email, String authProvider) {

    static UserProfile of(UserAccount account) {
        return new UserProfile(account.id(), account.name(), account.email(), account.authProvider().name());
    }
}
