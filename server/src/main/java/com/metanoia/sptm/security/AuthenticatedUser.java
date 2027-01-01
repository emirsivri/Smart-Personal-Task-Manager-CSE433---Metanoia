package com.metanoia.sptm.security;

import java.util.UUID;

/**
 * The principal of an authenticated request.
 *
 * @param userId from the verified access token. It is the only source of the owner id of records (DG-2).
 */
public record AuthenticatedUser(UUID userId, String role) {
}
