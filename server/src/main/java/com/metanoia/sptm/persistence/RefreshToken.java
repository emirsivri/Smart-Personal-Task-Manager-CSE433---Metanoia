package com.metanoia.sptm.persistence;

import java.time.Instant;
import java.util.UUID;

/** @param tokenHash the SHA-256 hash. The token itself must never reach the database. */
public record RefreshToken(
        UUID id, UUID userId, String tokenHash, Instant expiresAt, boolean revoked, Instant createdAt) {

    @Override
    public String toString() {
        return "RefreshToken[" + id + "]";
    }
}
