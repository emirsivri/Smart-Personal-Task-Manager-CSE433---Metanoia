package com.metanoia.sptm.persistence;

import com.metanoia.sptm.persistence.SyncTable.Column;
import com.metanoia.sptm.security.EnvelopeEncryptionService;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collection;
import java.util.Comparator;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;
import org.springframework.dao.EmptyResultDataAccessException;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

/**
 * Stores the synchronized records of all users. Every operation is restricted to one owner, whose id must come from a
 * verified access token (DG-2). Personal texts are encrypted in the database and plaintext in {@link SyncRecord}s.
 */
@Repository
public class PostgresRecordStore {

    private static final Comparator<SyncRecord> BY_VERSION = Comparator.comparingLong(SyncRecord::version);

    private final NamedParameterJdbcTemplate jdbc;
    private final EnvelopeEncryptionService encryption;

    public PostgresRecordStore(NamedParameterJdbcTemplate jdbc, EnvelopeEncryptionService encryption) {
        this.jdbc = jdbc;
        this.encryption = encryption;
    }

    /**
     * Returns a version that is greater than all earlier ones of the user.
     *
     * <p>Call this in the transaction that stores the record. It makes other transactions of the same user wait, so
     * that nobody can pull a version while a smaller one is still uncommitted.
     *
     * @throws EmptyResultDataAccessException if there is no such user
     */
    public long nextVersion(UUID userId) {
        return requireLong(
                "UPDATE user_account SET sync_version = sync_version + 1 WHERE id = :ownerId RETURNING sync_version",
                userId);
    }

    /**
     * Makes other transactions wait that lock the same user or call {@link #nextVersion} for them, until this
     * transaction ends. What is read afterwards cannot be changed by them anymore.
     *
     * @throws EmptyResultDataAccessException if there is no such user
     */
    public void lockOwner(UUID userId) {
        requireLong("SELECT sync_version FROM user_account WHERE id = :ownerId FOR UPDATE", userId);
    }

    /**
     * Returns the last version that was given to a record of the user.
     *
     * @throws EmptyResultDataAccessException if there is no such user
     */
    public long currentVersion(UUID userId) {
        return requireLong("SELECT sync_version FROM user_account WHERE id = :ownerId", userId);
    }

    /**
     * Creates or replaces a record of the owner. The sync columns are taken from the record, not from its payload.
     *
     * <p>For {@code user_account}, only the profile of an existing account is updated. The email address and sign-in
     * method in the payload are ignored, because they belong to IdentityService.
     *
     * @throws InvalidRecordException if the table is not synchronized or the payload does not fit it
     * @throws RecordOwnershipException if the record belongs to another user
     * @throws org.springframework.dao.DataIntegrityViolationException if a constraint of the schema is violated, for
     *     example because the record refers to a record of another user
     */
    public void upsert(UUID ownerId, SyncRecord record) {
        SyncTable table = SyncTable.of(record.tableName());
        List<UUID> key = parseKey(table, record.recordId());
        if (table.isKeyedByOwner() && !key.getFirst().equals(ownerId)) {
            throw new RecordOwnershipException(table.tableName());
        }
        if (table == SyncTable.USER_ACCOUNT && record.deleted()) {
            throw new InvalidRecordException("Accounts cannot be deleted by synchronizing");
        }
        Map<String, Object> values = toColumnValues(table, ownerId, key, record);
        MapSqlParameterSource parameters = new MapSqlParameterSource(values).addValue("ownerId", ownerId);
        String sql = table == SyncTable.USER_ACCOUNT
                ? updateSql(table, values.keySet())
                : upsertSql(table, values.keySet());
        if (jdbc.update(sql, parameters) == 0) {
            throw new RecordOwnershipException(table.tableName());
        }
    }

    /**
     * Returns the records of the owner, including tombstones, that changed after the given version, oldest version
     * first. All tables are read as of the same moment.
     */
    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public List<SyncRecord> query(UUID ownerId, long sinceVersion) {
        Optional<byte[]> dataKey = findDataKey(ownerId);
        if (dataKey.isEmpty()) {
            return List.of();
        }
        MapSqlParameterSource parameters =
                new MapSqlParameterSource("ownerId", ownerId).addValue("sinceVersion", sinceVersion);
        List<SyncRecord> records = new ArrayList<>();
        for (SyncTable table : SyncTable.values()) {
            records.addAll(jdbc.query(
                    selectSql(table) + " AND version > :sinceVersion",
                    parameters,
                    (row, rowNumber) -> toRecord(table, ownerId, dataKey.get(), row)));
        }
        // Stable, so records with the same version stay behind the ones that they refer to.
        records.sort(BY_VERSION);
        return records;
    }

    /**
     * Returns the record, which may be a tombstone, if it exists and belongs to the owner.
     *
     * @throws InvalidRecordException if the table is not synchronized or the record id is malformed
     */
    public Optional<SyncRecord> findRecord(UUID ownerId, String tableName, String recordId) {
        SyncTable table = SyncTable.of(tableName);
        List<UUID> key = parseKey(table, recordId);
        Optional<byte[]> dataKey = findDataKey(ownerId);
        if (dataKey.isEmpty()) {
            return Optional.empty();
        }
        MapSqlParameterSource parameters = new MapSqlParameterSource("ownerId", ownerId);
        StringBuilder sql = new StringBuilder(selectSql(table));
        for (int i = 0; i < key.size(); i++) {
            sql.append(" AND ").append(table.keyColumns().get(i)).append(" = :key").append(i);
            parameters.addValue("key" + i, key.get(i));
        }
        return jdbc.query(
                        sql.toString(),
                        parameters,
                        (row, rowNumber) -> toRecord(table, ownerId, dataKey.get(), row))
                .stream()
                .findFirst();
    }

    /** Whether the Mission Statement has a version, deleted or not, with this {@code version_no}. */
    public boolean hasMissionVersionNo(UUID ownerId, UUID missionStatementId, int versionNo) {
        return jdbc.queryForObject(
                """
                SELECT EXISTS (
                    SELECT 1 FROM mission_statement_version
                    WHERE owner_id = :ownerId AND mission_statement_id = :missionStatementId
                        AND version_no = :versionNo)
                """,
                new MapSqlParameterSource("ownerId", ownerId)
                        .addValue("missionStatementId", missionStatementId)
                        .addValue("versionNo", versionNo),
                Boolean.class);
    }

    /** Returns the highest {@code version_no} of the Mission Statement, including deleted versions, or 0. */
    public int findMaxMissionVersionNo(UUID ownerId, UUID missionStatementId) {
        return jdbc.queryForObject(
                """
                SELECT COALESCE(MAX(version_no), 0) FROM mission_statement_version
                WHERE owner_id = :ownerId AND mission_statement_id = :missionStatementId
                """,
                new MapSqlParameterSource("ownerId", ownerId).addValue("missionStatementId", missionStatementId),
                Integer.class);
    }

    private long requireLong(String sql, UUID ownerId) {
        Long value = jdbc.queryForObject(sql, new MapSqlParameterSource("ownerId", ownerId), Long.class);
        return value;
    }

    private Optional<byte[]> findDataKey(UUID ownerId) {
        return jdbc.query(
                        "SELECT encrypted_data_key FROM user_account WHERE id = :ownerId",
                        new MapSqlParameterSource("ownerId", ownerId),
                        (row, rowNumber) -> row.getBytes(1))
                .stream()
                .findFirst();
    }

    /** All columns to write with their SQL values, encrypted where necessary. */
    private Map<String, Object> toColumnValues(SyncTable table, UUID ownerId, List<UUID> key, SyncRecord record) {
        requireKnownColumns(table, record.payload());
        byte[] dataKey = findDataKey(ownerId)
                .orElseThrow(() -> new EmptyResultDataAccessException("There is no such user", 1));
        Map<String, Object> values = new LinkedHashMap<>();
        for (int i = 0; i < key.size(); i++) {
            values.put(table.keyColumns().get(i), key.get(i));
        }
        values.put(table.ownerColumn(), ownerId);
        for (Column column : table.columns()) {
            if (!column.writable()) {
                continue;
            }
            Object json = record.payload().get(column.name());
            if (json == null && !column.isNullable()) {
                throw new InvalidRecordException(column.name() + " is missing");
            }
            Object value = json == null ? null : column.type().parse(json, column.name());
            if (column.type() == ColumnType.ENCRYPTED_TEXT) {
                // The CHECK constraint of the schema only sees the ciphertext, which is never empty.
                if (table == SyncTable.TASK && column.name().equals("title") && "".equals(value)) {
                    throw new InvalidRecordException("title is empty");
                }
                value = encryption.encryptNullable(
                        (String) value, dataKey, aad(ownerId, table, column, joinKey(key)));
            }
            values.put(column.name(), value);
        }
        values.put("updated_at", OffsetDateTime.ofInstant(record.updatedAt(), ZoneOffset.UTC));
        values.put("version", record.version());
        values.put("deleted", record.deleted());
        return values;
    }

    /** Dropping unknown columns silently would lose data of the user. */
    private static void requireKnownColumns(SyncTable table, Map<String, Object> payload) {
        Set<String> known = new HashSet<>(table.keyColumns());
        known.addAll(List.of(table.ownerColumn(), "updated_at", "version", "deleted"));
        table.columns().forEach(column -> known.add(column.name()));
        if (!known.containsAll(payload.keySet())) {
            throw new InvalidRecordException("The payload has columns that " + table.tableName() + " does not have");
        }
    }

    private SyncRecord toRecord(SyncTable table, UUID ownerId, byte[] dataKey, ResultSet row) throws SQLException {
        List<UUID> key = new ArrayList<>();
        Map<String, Object> payload = new LinkedHashMap<>();
        for (String name : table.keyColumns()) {
            UUID value = row.getObject(name, UUID.class);
            key.add(value);
            payload.put(name, value.toString());
        }
        payload.put(table.ownerColumn(), ownerId.toString());
        String recordId = joinKey(key);
        for (Column column : table.columns()) {
            Object value = column.type().read(row, column.name());
            if (column.type() == ColumnType.ENCRYPTED_TEXT) {
                value = encryption.decryptNullable((String) value, dataKey, aad(ownerId, table, column, recordId));
            }
            payload.put(column.name(), value);
        }
        Instant updatedAt = row.getObject("updated_at", OffsetDateTime.class).toInstant();
        long version = row.getLong("version");
        boolean deleted = row.getBoolean("deleted");
        payload.put("updated_at", ColumnType.formatTimestamp(updatedAt));
        payload.put("version", version);
        payload.put("deleted", deleted);
        return new SyncRecord(table.tableName(), recordId, version, deleted, updatedAt, payload);
    }

    /** Binds a ciphertext to its owner, column and row, so that it cannot be moved to another place. */
    private static String aad(UUID ownerId, SyncTable table, Column column, String recordId) {
        return String.join(":", ownerId.toString(), table.tableName(), column.name(), recordId);
    }

    private static List<UUID> parseKey(SyncTable table, String recordId) {
        String[] parts = recordId.split(":", -1);
        if (parts.length != table.keyColumns().size()) {
            throw new InvalidRecordException("The record id is not valid");
        }
        return Arrays.stream(parts)
                .map(part -> (UUID) ColumnType.UUID_KEY.parse(part, "the record id"))
                .toList();
    }

    private static String joinKey(List<UUID> key) {
        return key.stream().map(UUID::toString).collect(Collectors.joining(":"));
    }

    // All names in the SQL below come from SyncTable, never from a request.

    private static String selectSql(SyncTable table) {
        return "SELECT * FROM " + table.tableName() + " WHERE " + table.ownerColumn() + " = :ownerId";
    }

    private static String updateSql(SyncTable table, Collection<String> columns) {
        return "UPDATE " + table.tableName()
                + " SET " + columns.stream().map(name -> name + " = :" + name).collect(Collectors.joining(", "))
                + " WHERE " + table.ownerColumn() + " = :ownerId";
    }

    /** Affects no row if the record exists with another owner. */
    private static String upsertSql(SyncTable table, Collection<String> columns) {
        return "INSERT INTO " + table.tableName() + " (" + String.join(", ", columns) + ")"
                + " VALUES (" + columns.stream().map(name -> ":" + name).collect(Collectors.joining(", ")) + ")"
                + " ON CONFLICT (" + String.join(", ", table.keyColumns()) + ") DO UPDATE SET "
                + columns.stream().map(name -> name + " = EXCLUDED." + name).collect(Collectors.joining(", "))
                + " WHERE " + table.tableName() + "." + table.ownerColumn() + " = :ownerId";
    }
}
