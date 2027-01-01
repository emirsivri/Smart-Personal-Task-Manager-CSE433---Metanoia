package com.metanoia.sptm.persistence;

import com.metanoia.sptm.persistence.UserAccount.AuthProvider;
import com.metanoia.sptm.security.EnvelopeEncryptionService;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.Locale;
import java.util.Optional;
import java.util.UUID;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

/** Stores accounts for IdentityService. Email addresses are not case-sensitive. */
@Repository
public class UserAccountStore {

    private final NamedParameterJdbcTemplate jdbc;
    private final EnvelopeEncryptionService encryption;

    public UserAccountStore(NamedParameterJdbcTemplate jdbc, EnvelopeEncryptionService encryption) {
        this.jdbc = jdbc;
        this.encryption = encryption;
    }

    /**
     * Creates an account with its own data key.
     *
     * @param passwordHash null for accounts that only sign in with Google
     * @throws org.springframework.dao.DuplicateKeyException if the id or email address is in use
     */
    public UserAccount create(
            UUID id, String name, String email, String passwordHash, AuthProvider authProvider, Instant now) {
        String normalizedEmail = normalize(email);
        jdbc.update(
                """
                INSERT INTO user_account
                    (id, name, email, password_hash, auth_provider, encrypted_data_key, updated_at)
                VALUES (:id, :name, :email, :passwordHash, :authProvider, :dataKey, :now)
                """,
                new MapSqlParameterSource("id", id)
                        .addValue("name", name)
                        .addValue("email", normalizedEmail)
                        .addValue("passwordHash", passwordHash)
                        .addValue("authProvider", authProvider.name())
                        .addValue("dataKey", encryption.generateWrappedDataKey())
                        .addValue("now", OffsetDateTime.ofInstant(now, ZoneOffset.UTC)));
        return new UserAccount(id, name, normalizedEmail, passwordHash, authProvider, 0, null);
    }

    public Optional<UserAccount> findById(UUID id) {
        return find("id = :value", id);
    }

    public Optional<UserAccount> findByEmail(String email) {
        return find("email = :value", normalize(email));
    }

    /**
     * Counts a failed login. An expired lock is removed, and counting starts again at 1.
     *
     * @return the number of failed logins so far
     */
    public int recordFailedLogin(UUID id, Instant now) {
        Integer attempts = jdbc.queryForObject(
                """
                UPDATE user_account
                SET failed_login_attempts = CASE WHEN locked_until <= :now THEN 1 ELSE failed_login_attempts + 1 END,
                    locked_until = CASE WHEN locked_until <= :now THEN NULL ELSE locked_until END
                WHERE id = :id
                RETURNING failed_login_attempts
                """,
                new MapSqlParameterSource("id", id).addValue("now", OffsetDateTime.ofInstant(now, ZoneOffset.UTC)),
                Integer.class);
        return attempts;
    }

    public void lockUntil(UUID id, Instant lockedUntil) {
        jdbc.update(
                "UPDATE user_account SET locked_until = :lockedUntil WHERE id = :id",
                new MapSqlParameterSource("id", id)
                        .addValue("lockedUntil", OffsetDateTime.ofInstant(lockedUntil, ZoneOffset.UTC)));
    }

    /**
     * Forgets the failed logins and an expired lock.
     *
     * @return false if the account is locked, possibly since a moment ago by a concurrent login
     */
    public boolean resetLoginFailures(UUID id, Instant now) {
        return jdbc.update(
                        """
                        UPDATE user_account SET failed_login_attempts = 0, locked_until = NULL
                        WHERE id = :id AND (locked_until IS NULL OR locked_until <= :now)
                        """,
                        new MapSqlParameterSource("id", id)
                                .addValue("now", OffsetDateTime.ofInstant(now, ZoneOffset.UTC)))
                == 1;
    }

    private Optional<UserAccount> find(String condition, Object value) {
        return jdbc.query(
                        """
                        SELECT id, name, email, password_hash, auth_provider, failed_login_attempts, locked_until
                        FROM user_account
                        WHERE NOT deleted AND\s""" + condition,
                        new MapSqlParameterSource("value", value),
                        UserAccountStore::toAccount)
                .stream()
                .findFirst();
    }

    private static UserAccount toAccount(ResultSet row, int rowNumber) throws SQLException {
        OffsetDateTime lockedUntil = row.getObject("locked_until", OffsetDateTime.class);
        return new UserAccount(
                row.getObject("id", UUID.class),
                row.getString("name"),
                row.getString("email"),
                row.getString("password_hash"),
                AuthProvider.valueOf(row.getString("auth_provider")),
                row.getInt("failed_login_attempts"),
                lockedUntil == null ? null : lockedUntil.toInstant());
    }

    private static String normalize(String email) {
        return email.strip().toLowerCase(Locale.ROOT);
    }
}
