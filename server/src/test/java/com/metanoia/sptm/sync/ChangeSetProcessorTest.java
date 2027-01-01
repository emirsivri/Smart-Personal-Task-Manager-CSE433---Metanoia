package com.metanoia.sptm.sync;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.metanoia.sptm.persistence.InvalidRecordException;
import com.metanoia.sptm.persistence.PostgresRecordStore;
import com.metanoia.sptm.persistence.ProcessedChangeStore;
import com.metanoia.sptm.persistence.RecordOwnershipException;
import com.metanoia.sptm.persistence.SyncRecord;
import com.metanoia.sptm.sync.IncomingChange.Operation;
import java.time.Clock;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.Test;

/** What needs no database. {@code SyncControllerIntegrationTest} covers the rest. */
class ChangeSetProcessorTest {

    private static final Instant NOW = Instant.parse("2026-12-31T12:00:00Z");

    private final FakeRecordStore store = new FakeRecordStore();
    private final ChangeSetProcessor processor =
            new ChangeSetProcessor(store, new NothingProcessed(), Clock.systemUTC());
    private final UUID user = UUID.randomUUID();
    private final IncomingChange change = new IncomingChange(
            UUID.randomUUID(), "context", "c", Operation.UPSERT, 0, NOW, Map.of("name", "@home"));

    private static SyncRecord record(String id, long version, boolean deleted) {
        return new SyncRecord("context", id, version, deleted, NOW, Map.of());
    }

    /** Holds the records of one user and remembers the calls that matter. */
    private static final class FakeRecordStore extends PostgresRecordStore {

        private final List<SyncRecord> records = new ArrayList<>();
        private final List<String> calls = new ArrayList<>();
        private RuntimeException failure;
        private long version;

        private FakeRecordStore() {
            super(null, null);
        }

        @Override
        public void lockOwner(UUID userId) {
            calls.add("lock");
        }

        @Override
        public Optional<SyncRecord> findRecord(UUID ownerId, String tableName, String recordId) {
            calls.add("find");
            if (failure != null) {
                throw failure;
            }
            return records.stream().filter(record -> record.recordId().equals(recordId)).findFirst();
        }

        @Override
        public long nextVersion(UUID userId) {
            return ++version;
        }

        @Override
        public long currentVersion(UUID userId) {
            return version;
        }

        @Override
        public void upsert(UUID ownerId, SyncRecord record) {
            calls.add("upsert");
            records.add(record);
        }

        @Override
        public List<SyncRecord> query(UUID ownerId, long sinceVersion) {
            return records.stream().filter(record -> record.version() > sinceVersion).toList();
        }
    }

    private static final class NothingProcessed extends ProcessedChangeStore {

        private NothingProcessed() {
            super(null);
        }

        @Override
        public Optional<Long> findAppliedVersion(UUID userId, UUID changeId) {
            return Optional.empty();
        }

        @Override
        public void record(UUID userId, UUID changeId, long appliedVersion, Instant now) {
        }
    }

    @Test
    void userIsLockedBeforeAnythingIsRead() {
        PushResult result = processor.apply(user, List.of(change));

        assertThat(result).isEqualTo(new PushResult(List.of(change.changeId()), 1, List.of()));
        assertThat(store.calls).containsExactly("lock", "find", "upsert");
        assertThat(store.records)
                .containsExactly(new SyncRecord("context", "c", 1, false, NOW, change.payload()));
    }

    @Test
    void conflictingChangesAreNotStored() {
        SyncRecord current = record("c", 4, false);
        store.records.add(current);
        store.version = 9;

        PushResult result = processor.apply(user, List.of(change));

        assertThat(result).isEqualTo(new PushResult(List.of(), 9, List.of(
                new RecordConflict(change.changeId(), "context", "c", ServerRecord.of(current)))));
        assertThat(store.records).containsExactly(current);
    }

    @Test
    void storeExceptionsAreTranslated() {
        store.failure = new InvalidRecordException("reason");
        assertThatThrownBy(() -> processor.apply(user, List.of(change)))
                .isInstanceOf(InvalidSyncRequestException.class)
                .hasMessage("reason");

        store.failure = new RecordOwnershipException("context");
        assertThatThrownBy(() -> processor.apply(user, List.of(change)))
                .isInstanceOf(RecordAccessDeniedException.class);
    }

    @Test
    void negativeVersionsAreRejected() {
        assertThatThrownBy(() -> processor.changesSince(user, -1)).isInstanceOf(InvalidSyncRequestException.class);
    }

    @Test
    void clientsThatMissedPurgedTombstonesReceiveAllExistingRecords() {
        store.records.addAll(List.of(record("a", 1, false), record("b", 12, true)));
        store.version = 20;

        ChangeSet outdated = processor.changesSince(user, 9, 10);
        assertThat(outdated.fullResyncRequired()).isTrue();
        assertThat(outdated.serverVersion()).isEqualTo(20);
        assertThat(outdated.changes()).extracting(ServerRecord::recordId).containsExactly("a");

        ChangeSet recent = processor.changesSince(user, 10, 10);
        assertThat(recent.fullResyncRequired()).isFalse();
        assertThat(recent.changes()).extracting(ServerRecord::recordId).containsExactly("b");

        // A new client has nothing that could have been deleted.
        ChangeSet first = processor.changesSince(user, 0, 10);
        assertThat(first.fullResyncRequired()).isFalse();
        assertThat(first.changes()).hasSize(2);
    }
}
