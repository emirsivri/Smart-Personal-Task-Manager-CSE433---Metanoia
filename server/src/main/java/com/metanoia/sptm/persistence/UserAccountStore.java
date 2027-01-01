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
