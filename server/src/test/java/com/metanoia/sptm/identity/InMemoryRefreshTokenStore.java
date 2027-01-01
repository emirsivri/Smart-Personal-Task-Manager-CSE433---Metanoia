package com.metanoia.sptm.identity;

import com.metanoia.sptm.persistence.RefreshToken;
import com.metanoia.sptm.persistence.RefreshTokenStore;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

/** Replaces the database in unit tests. */
class InMemoryRefreshTokenStore extends RefreshTokenStore {

    final Map<String, RefreshToken> tokens = new LinkedHashMap<>();

    InMemoryRefreshTokenStore() {
        super(null);
    }

    @Override
    public void insert(RefreshToken token) {
        tokens.put(token.tokenHash(), token);
    }

    @Override
    public Optional<RefreshToken> findByHash(String tokenHash) {
        return Optional.ofNullable(tokens.get(tokenHash));
    }

    @Override
    public boolean revoke(UUID userId, String tokenHash) {
        RefreshToken token = tokens.get(tokenHash);
        if (token == null || token.revoked() || !token.userId().equals(userId)) {
            return false;
        }
        insert(new RefreshToken(
                token.id(), userId, tokenHash, token.expiresAt(), true, token.createdAt()));
        return true;
    }
}
