package com.metanoia.sptm.persistence;

import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.Optional;
import java.util.UUID;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

/** Stores the hashes of refresh tokens for IdentityService. */
@Repository
public class RefreshTokenStore {

    private final NamedParameterJdbcTemplate jdbc;

    public RefreshTokenStore(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public void insert(RefreshToken token) {
        jdbc.update(
                """
                INSERT INTO refresh_token (id, user_id, token_hash, expires_at, revoked, created_at)
                VALUES (:id, :userId, :tokenHash, :expiresAt, :revoked, :createdAt)
                """,
                new MapSqlParameterSource("id", token.id())
                        .addValue("userId", token.userId())
                        .addValue("tokenHash", token.tokenHash())
                        .addValue("expiresAt", OffsetDateTime.ofInstant(token.expiresAt(), ZoneOffset.UTC))
                        .addValue("revoked", token.revoked())
                        .addValue("createdAt", OffsetDateTime.ofInstant(token.createdAt(), ZoneOffset.UTC)));
    }

    /** Also returns expired and revoked tokens. The hash itself proves who the owner is. */
    public Optional<RefreshToken> findByHash(String tokenHash) {
        return jdbc.query(
                        "SELECT * FROM refresh_token WHERE token_hash = :tokenHash",
                        new MapSqlParameterSource("tokenHash", tokenHash),
                        (row, rowNumber) -> new RefreshToken(
                                row.getObject("id", UUID.class),
                                row.getObject("user_id", UUID.class),
                                row.getString("token_hash"),
                                row.getObject("expires_at", OffsetDateTime.class).toInstant(),
                                row.getBoolean("revoked"),
                                row.getObject("created_at", OffsetDateTime.class).toInstant()))
                .stream()
                .findFirst();
    }

    /**
     * Revokes a token of the user.
     *
     * @return false if there is no such token or it is already revoked. Of two concurrent calls, only one returns true.
     */
    public boolean revoke(UUID userId, String tokenHash) {
        return jdbc.update(
                        """
                        UPDATE refresh_token SET revoked = TRUE
                        WHERE user_id = :userId AND token_hash = :tokenHash AND NOT revoked
                        """,
                        new MapSqlParameterSource("userId", userId).addValue("tokenHash", tokenHash))
                == 1;
    }
}
