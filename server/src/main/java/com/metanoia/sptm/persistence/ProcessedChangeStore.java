package com.metanoia.sptm.persistence;

import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.Optional;
import java.util.UUID;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

/** Remembers which pushed changes were applied, so that SyncService can recognize repeated ones. */
@Repository
public class ProcessedChangeStore {

    private final NamedParameterJdbcTemplate jdbc;

    public ProcessedChangeStore(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    /** Returns the version that the change of the user was given, or nothing if it has not been applied. */
    public Optional<Long> findAppliedVersion(UUID userId, UUID changeId) {
        return jdbc.query(
                        """
                        SELECT applied_version FROM processed_change
                        WHERE user_id = :userId AND change_id = :changeId
                        """,
                        new MapSqlParameterSource("userId", userId).addValue("changeId", changeId),
                        (row, rowNumber) -> row.getLong(1))
                .stream()
                .findFirst();
    }

    /**
     * Call this in the transaction that applies the change.
     *
     * @throws org.springframework.dao.DuplicateKeyException if the change was already recorded
     */
    public void record(UUID userId, UUID changeId, long appliedVersion, Instant now) {
        jdbc.update(
                """
                INSERT INTO processed_change (change_id, user_id, applied_version, processed_at)
                VALUES (:changeId, :userId, :appliedVersion, :now)
                """,
                new MapSqlParameterSource("userId", userId)
                        .addValue("changeId", changeId)
                        .addValue("appliedVersion", appliedVersion)
                        .addValue("now", OffsetDateTime.ofInstant(now, ZoneOffset.UTC)));
    }
}
