package com.metanoia.sptm.sync;

import com.metanoia.sptm.persistence.InvalidRecordException;
import com.metanoia.sptm.persistence.PostgresRecordStore;
import com.metanoia.sptm.persistence.ProcessedChangeStore;
import com.metanoia.sptm.persistence.RecordOwnershipException;
import com.metanoia.sptm.persistence.SyncRecord;
import com.metanoia.sptm.sync.IncomingChange.Operation;
import java.time.Clock;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

/** Applies the changes of one device and tells other devices of the same user about them (DG-4, SDD 3.6.1). */
@Service
public class ChangeSetProcessor {

    private static final String MISSION_VERSION_TABLE = "mission_statement_version";
    private static final String VERSION_NO = "version_no";

    /** Tombstones are not purged yet, so every client can be brought up to date with a delta. */
    private static final long NOTHING_PURGED = 0;

    private final PostgresRecordStore records;
    private final ProcessedChangeStore processedChanges;
    private final Clock clock;

    public ChangeSetProcessor(PostgresRecordStore records, ProcessedChangeStore processedChanges, Clock clock) {
        this.records = records;
        this.processedChanges = processedChanges;
        this.clock = clock;
    }

    /**
     * Applies the changes in order. Conflicting ones are skipped and returned. Any other problem undoes the whole push.
     *
     * @param userId from the verified access token
     * @throws InvalidSyncRequestException if a change does not fit the synchronized tables
     * @throws RecordAccessDeniedException if a record belongs to another user
     * @throws org.springframework.dao.DataIntegrityViolationException if a change violates a constraint of the
     *     database, or its id was already used by another user
     */
    @Transactional
    public PushResult apply(UUID userId, List<IncomingChange> changes) {
        // Otherwise two devices could pass the version check at the same time, and one would overwrite the other.
        records.lockOwner(userId);
        Push push = new Push(userId);
        try {
            changes.forEach(push::apply);
        } catch (InvalidRecordException e) {
            throw new InvalidSyncRequestException(e.getMessage());
        } catch (RecordOwnershipException e) {
            throw new RecordAccessDeniedException();
        }
        return new PushResult(push.acceptedIds, records.currentVersion(userId), push.conflicts);
    }

    /**
     * Returns what changed after the given version, oldest change first.
     *
     * @throws InvalidSyncRequestException if the version is negative
     */
    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public ChangeSet changesSince(UUID userId, long sinceVersion) {
        return changesSince(userId, sinceVersion, NOTHING_PURGED);
    }

    /**
     * @param purgedBeforeVersion tombstones with a smaller version may be gone. Clients that have not seen them need
     *     all records, to find out which of theirs were deleted.
     */
    ChangeSet changesSince(UUID userId, long sinceVersion, long purgedBeforeVersion) {
        if (sinceVersion < 0) {
            throw new InvalidSyncRequestException("since must not be negative");
        }
        boolean fullResync = sinceVersion > 0 && sinceVersion < purgedBeforeVersion;
        List<ServerRecord> changes = records.query(userId, fullResync ? 0 : sinceVersion).stream()
                .filter(record -> !fullResync || !record.deleted())
                .map(ServerRecord::of)
                .toList();
        return new ChangeSet(records.currentVersion(userId), fullResync, changes);
    }

    /** The state of one call of {@link #apply}. */
    private final class Push {

        private final UUID userId;
        private final List<UUID> acceptedIds = new ArrayList<>();
        private final List<RecordConflict> conflicts = new ArrayList<>();

        /**
         * The base version of the last accepted change per record. While the device is offline, all its changes of a
         * record have the same one, so later changes with it continue the accepted one.
         */
        private final Map<RecordKey, Long> acceptedBaseVersions = new HashMap<>();

        private record RecordKey(String tableName, String recordId) {
        }

        private Push(UUID userId) {
            this.userId = userId;
        }

        private void apply(IncomingChange change) {
            RecordKey key = new RecordKey(change.tableName(), change.recordId());
            Optional<SyncRecord> existing = records.findRecord(userId, change.tableName(), change.recordId());
            Optional<Long> appliedVersion = processedChanges.findAppliedVersion(userId, change.changeId());
            if (appliedVersion.isPresent()) {
                acceptedIds.add(change.changeId());
                // The device may have changed the record again before it repeated this push.
                if (existing.isPresent() && existing.get().version() == appliedVersion.get()) {
                    acceptedBaseVersions.put(key, change.baseVersion());
                }
                return;
            }
            if (existing.isPresent() && !isBasedOn(existing.get(), key, change)) {
                conflicts.add(new RecordConflict(
                        change.changeId(),
                        change.tableName(),
                        change.recordId(),
                        ServerRecord.of(existing.get())));
                return;
            }
            store(change, existing);
            acceptedIds.add(change.changeId());
            acceptedBaseVersions.put(key, change.baseVersion());
        }

        private boolean isBasedOn(SyncRecord existing, RecordKey key, IncomingChange change) {
            Long acceptedBaseVersion = acceptedBaseVersions.get(key);
            return change.baseVersion() == existing.version()
                    || (acceptedBaseVersion != null && change.baseVersion() == acceptedBaseVersion);
        }

        private void store(IncomingChange change, Optional<SyncRecord> existing) {
            long version = records.nextVersion(userId);
            records.upsert(userId, new SyncRecord(
                    change.tableName(),
                    change.recordId(),
                    version,
                    change.operation() == Operation.DELETE,
                    change.updatedAt(),
                    change.tableName().equals(MISSION_VERSION_TABLE)
                            ? withServerVersionNo(change.payload(), existing)
                            : change.payload()));
            processedChanges.record(userId, change.changeId(), version, clock.instant());
        }

        /**
         * Devices number the versions of the Mission Statement independently, so two can have the same number. The one
         * that arrives later gets the next free number, and keeps it when the device pushes it again with its own.
         */
        private Map<String, Object> withServerVersionNo(Map<String, Object> payload, Optional<SyncRecord> existing) {
            if (existing.isPresent()) {
                return withVersionNo(payload, existing.get().payload().get(VERSION_NO));
            }
            // The id of the Mission Statement is always the id of its owner. Other types are rejected when storing.
            if (payload.get(VERSION_NO) instanceof Integer versionNo
                    && records.hasMissionVersionNo(userId, userId, versionNo)) {
                return withVersionNo(payload, records.findMaxMissionVersionNo(userId, userId) + 1);
            }
            return payload;
        }

        private static Map<String, Object> withVersionNo(Map<String, Object> payload, Object versionNo) {
            Map<String, Object> changed = new HashMap<>(payload);
            changed.put(VERSION_NO, versionNo);
            return changed;
        }
    }
}
