package com.metanoia.sptm.persistence;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.metanoia.sptm.persistence.UserAccount.AuthProvider;
import com.metanoia.sptm.security.EncryptionException;
import java.time.Instant;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.stream.Collectors;
import java.util.stream.LongStream;
import org.assertj.core.api.ThrowableAssert.ThrowingCallable;
import org.flywaydb.core.Flyway;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.dao.EmptyResultDataAccessException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

/** Runs against the local PostgreSQL. Every test is rolled back, so the database stays as it was. */
@SpringBootTest
@ActiveProfiles("integration-test")
@Transactional
class PostgresRecordStoreIntegrationTest {

    private static final Instant NOW = Instant.parse("2026-12-31T12:00:00.123Z");
    private static final String NOW_TEXT = "2026-12-31T12:00:00.123Z";

    private static final String[] SYNCHRONIZED_TABLES = {
        "user_account", "mission_statement", "mission_statement_version", "focus_area", "task", "subtask",
        "checklist_item", "context", "task_context", "inbox_item", "deadline_representation", "time_spent_entry"
    };

    @Autowired
    private PostgresRecordStore store;

    @Autowired
    private UserAccountStore accounts;

    @Autowired
    private RefreshTokenStore tokens;

    @Autowired
    private ProcessedChangeStore changes;

    @Autowired
    private JdbcTemplate jdbc;

    @Autowired
    private Flyway flyway;

    @Autowired
    private PlatformTransactionManager transactionManager;

    private final UUID alice = UUID.randomUUID();
    private final UUID bob = UUID.randomUUID();

    @BeforeEach
    void createUsers() {
        createUser(alice);
        createUser(bob);
    }

    private void createUser(UUID id) {
        accounts.create(id, "Name", id + "@Example.com", "hash", AuthProvider.LOCAL, NOW);
    }

    // Records as the clients send them

    private static Map<String, Object> payload(Object... keysAndValues) {
        Map<String, Object> payload = new HashMap<>();
        for (int i = 0; i < keysAndValues.length; i += 2) {
            payload.put((String) keysAndValues[i], keysAndValues[i + 1]);
        }
        return payload;
    }

    private static Map<String, Object> with(Map<String, Object> payload, String column, Object value) {
        Map<String, Object> changed = new HashMap<>(payload);
        changed.put(column, value);
        return changed;
    }

    /** Stores the record under the next version of the owner and returns its id. */
    private String save(UUID owner, String table, String recordId, Map<String, Object> payload) {
        store.upsert(owner, new SyncRecord(table, recordId, store.nextVersion(owner), false, NOW, payload));
        return recordId;
    }

    private String save(UUID owner, String table, Map<String, Object> payload) {
        return save(owner, table, UUID.randomUUID().toString(), payload);
    }

    private void saveMission(UUID owner) {
        save(owner, "mission_statement", owner.toString(),
                payload("current_version", 1, "last_updated", NOW_TEXT));
    }

    private static Map<String, Object> focusArea(UUID owner) {
        return payload("mission_statement_id", owner.toString(), "name", "Health", "description", "Body and mind");
    }

    private static Map<String, Object> missionTask(UUID owner) {
        return payload(
                "title", "Call the bank",
                "description", "About the loan",
                "due_date", null,
                "location", null,
                "priority", "High",
                "status", "NotStarted",
                "quadrant", null,
                "next_action", false,
                "archived", false,
                "mission_statement_id", owner.toString(),
                "focus_area_id", null,
                "source_appointment_ref", null);
    }

    private static Map<String, Object> timeSpent(String taskId, int minutes) {
        return payload("task_id", taskId, "date", "2026-12-31", "duration_minutes", minutes);
    }

    private SyncRecord find(UUID owner, String table, String recordId) {
        return store.findRecord(owner, table, recordId).orElseThrow();
    }

    /** Runs the action in a savepoint, because a failed statement would otherwise end the transaction. */
    private void assertRejected(Class<? extends Exception> type, ThrowingCallable action) {
        TransactionTemplate nested = new TransactionTemplate(transactionManager);
        nested.setPropagationBehavior(TransactionDefinition.PROPAGATION_NESTED);
        assertThatThrownBy(() -> nested.executeWithoutResult(status -> {
            try {
                action.call();
            } catch (RuntimeException e) {
                throw e;
            } catch (Throwable e) {
                throw new AssertionError(e);
            }
        })).isInstanceOf(type);
    }

    // Schema

    @Test
    void migrationIsAppliedAndHasNoAppointments() {
        assertThat(flyway.info().current().getVersion().getVersion()).isEqualTo("1");
        assertThat(flyway.info().pending()).isEmpty();
        assertThat(tablesIn(jdbc.queryForObject("SELECT current_schema()", String.class)))
                .contains(SYNCHRONIZED_TABLES)
                .contains("refresh_token", "processed_change")
                .doesNotContain("appointment");
    }

    /** The shared database is migrated only once, so this repeats it in a schema of its own. */
    @Test
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    void migrationAppliesToAnEmptySchema() {
        String schema = "test_" + UUID.randomUUID().toString().replace("-", "");
        try {
            Flyway.configure()
                    .dataSource(jdbc.getDataSource())
                    .schemas(schema)
                    .load()
                    .migrate();

            List<String> expected = new ArrayList<>(List.of(SYNCHRONIZED_TABLES));
            expected.addAll(List.of("refresh_token", "processed_change", "flyway_schema_history"));
            assertThat(tablesIn(schema)).containsExactlyInAnyOrderElementsOf(expected);
        } finally {
            jdbc.execute("DROP SCHEMA IF EXISTS " + schema + " CASCADE");
            jdbc.update("DELETE FROM user_account WHERE id IN (?, ?)", alice, bob);
        }
    }

    private List<String> tablesIn(String schema) {
        return jdbc.queryForList(
                "SELECT table_name FROM information_schema.tables WHERE table_schema = ?", String.class, schema);
    }

    @Test
    void storedRecordsMustSatisfyTheSchema() {
        saveMission(alice);
        String area = save(alice, "focus_area", focusArea(alice));
        Map<String, Object> task = missionTask(alice);
        String taskId = save(alice, "task", task);

        for (Map<String, Object> invalid : List.of(
                with(task, "focus_area_id", area),
                with(task, "mission_statement_id", null),
                with(task, "archived", true),
                with(task, "priority", "Urgent"),
                with(task, "status", "Done"),
                with(task, "quadrant", "Q5"))) {
            assertRejected(DataIntegrityViolationException.class, () -> save(alice, "task", invalid));
        }
        for (int minutes : List.of(0, -5)) {
            assertRejected(
                    DataIntegrityViolationException.class,
                    () -> save(alice, "time_spent_entry", timeSpent(taskId, minutes)));
        }
        assertRejected(
                DataIntegrityViolationException.class,
                () -> save(alice, "mission_statement", alice.toString(),
                        payload("current_version", 0, "last_updated", NOW_TEXT)));

        save(alice, "task", with(with(task, "archived", true), "status", "Completed"));
        save(alice, "time_spent_entry", timeSpent(taskId, 1));
    }

    @Test
    void focusAreasInUseCannotBeDeletedButTasksTakeTheirPartsAlong() {
        saveMission(alice);
        String area = save(alice, "focus_area", focusArea(alice));
        String task = save(alice, "task",
                with(with(missionTask(alice), "mission_statement_id", null), "focus_area_id", area));
        save(alice, "time_spent_entry", timeSpent(task, 30));

        assertRejected(
                DataIntegrityViolationException.class,
                () -> jdbc.update("DELETE FROM focus_area WHERE id = ?::uuid", area));

        jdbc.update("DELETE FROM task WHERE id = ?::uuid", task);
        assertThat(jdbc.queryForObject(
                "SELECT count(*) FROM time_spent_entry WHERE owner_id = ?", Integer.class, alice)).isZero();
        assertThat(jdbc.update("DELETE FROM focus_area WHERE id = ?::uuid", area)).isEqualTo(1);
    }

    // Records

    @Test
    void personalTextsAreEncryptedInTheDatabase() {
        saveMission(alice);
        save(alice, "mission_statement_version", payload(
                "mission_statement_id", alice.toString(), "version_no", 1,
                "text", "PLAIN mission", "created_at", NOW_TEXT));
        save(alice, "focus_area", payload(
                "mission_statement_id", alice.toString(), "name", "PLAIN area", "description", "PLAIN area details"));
        Map<String, Object> task = with(with(with(missionTask(alice),
                "title", "PLAIN task"), "description", "PLAIN task details"), "location", "PLAIN location");
        String taskId = save(alice, "task", task);
        save(alice, "subtask", payload(
                "task_id", taskId, "title", "PLAIN subtask", "status", "NotStarted", "position", 0));
        save(alice, "checklist_item", payload(
                "task_id", taskId, "text", "PLAIN checklist item", "done", false, "position", 0));
        save(alice, "context", payload("name", "PLAIN context"));
        save(alice, "inbox_item", payload("text", "PLAIN inbox item", "captured_on", NOW_TEXT, "processed", false));

        Map<String, List<String>> encryptedColumns = Map.of(
                "mission_statement_version", List.of("text"),
                "focus_area", List.of("name", "description"),
                "task", List.of("title", "description", "location"),
                "subtask", List.of("title"),
                "checklist_item", List.of("text"),
                "context", List.of("name"),
                "inbox_item", List.of("text"));
        Map<String, SyncRecord> records = store.query(alice, 0).stream()
                .collect(Collectors.toMap(SyncRecord::tableName, record -> record));
        encryptedColumns.forEach((table, columns) -> {
            // The whole row as text, so that a copy in any other column would be found too.
            String row = jdbc.queryForObject(
                    "SELECT r::text FROM " + table + " r WHERE owner_id = ?", String.class, alice);
            assertThat(row).doesNotContain("PLAIN");
            for (String column : columns) {
                assertThat(jdbc.queryForObject(
                        "SELECT " + column + " FROM " + table + " WHERE owner_id = ?", String.class, alice))
                        .isBase64();
                assertThat(records.get(table).payload().get(column)).asString().startsWith("PLAIN");
            }
        });
        assertThat(records.get("task").payload()).containsAllEntriesOf(task);
    }

    @Test
    void missingLocationStaysNull() {
        saveMission(alice);
        String task = save(alice, "task", missionTask(alice));

        assertThat(jdbc.queryForObject("SELECT location IS NULL FROM task WHERE id = ?::uuid", Boolean.class, task))
                .isTrue();
        assertThat(find(alice, "task", task).payload()).containsEntry("location", null);
    }

    @Test
    void ciphertextCannotBeMovedToAnotherRow() {
        String first = save(alice, "context", payload("name", "@home"));
        String second = save(alice, "context", payload("name", "@work"));

        jdbc.update("""
                UPDATE context SET name = (SELECT name FROM context WHERE id = ?::uuid) WHERE id = ?::uuid
                """, first, second);

        assertThatThrownBy(() -> store.findRecord(alice, "context", second)).isInstanceOf(EncryptionException.class);
    }

    @Test
    void allTablesKeepTheirValues() {
        Map<String, Map<String, Object>> expected = new HashMap<>();
        saveMission(alice);
        expected.put("mission_statement", payload(
                "id", alice.toString(), "owner_id", alice.toString(), "current_version", 1,
                "last_updated", NOW_TEXT, "updated_at", NOW_TEXT, "version", 1L, "deleted", false));
        Map<String, Object> task = with(with(missionTask(alice),
                "due_date", "2027-01-05T09:30:00+03:00"), "source_appointment_ref", "ref");
        String taskId = save(alice, "task", task);
        expected.put("task", with(task, "due_date", "2027-01-05T06:30:00.000Z"));
        expected.put("time_spent_entry", timeSpent(taskId, 90));
        expected.put("deadline_representation", payload(
                "task_id", taskId, "due_date_time", NOW_TEXT, "external_id", "x", "last_synchronized", NOW_TEXT));
        for (String table : List.of("time_spent_entry", "deadline_representation")) {
            save(alice, table, expected.get(table));
        }
        String context = save(alice, "context", payload("name", "@home"));
        String link = save(alice, "task_context", taskId + ":" + context,
                payload("task_id", taskId, "context_id", context));
        expected.put("task_context", payload("task_id", taskId, "context_id", context, "owner_id", alice.toString()));

        List<SyncRecord> records = store.query(alice, 0);

        for (SyncRecord record : records) {
            assertThat(record.payload()).containsAllEntriesOf(expected.getOrDefault(record.tableName(), Map.of()));
            assertThat(record.updatedAt()).isEqualTo(NOW);
            assertThat(store.findRecord(alice, record.tableName(), record.recordId())).contains(record);
        }
        assertThat(records).extracting(SyncRecord::tableName).containsAll(expected.keySet());
        assertThat(find(alice, "task_context", link).recordId()).isEqualTo(link);
    }

    @Test
    void queryReturnsChangesAndTombstonesSinceAVersionInOrder() {
        String first = save(alice, "context", payload("name", "@home"));
        String second = save(alice, "inbox_item",
                payload("text", "Idea", "captured_on", NOW_TEXT, "processed", false));
        store.upsert(alice, new SyncRecord(
                "context", first, store.nextVersion(alice), true, NOW.plusSeconds(1), payload("name", "@home")));

        assertThat(store.query(alice, 0)).extracting(SyncRecord::recordId).containsExactly(second, first);
        SyncRecord tombstone = store.query(alice, 2).getFirst();
        assertThat(tombstone.recordId()).isEqualTo(first);
        assertThat(tombstone.deleted()).isTrue();
        assertThat(tombstone.version()).isEqualTo(3);
        assertThat(store.query(alice, 3)).isEmpty();
        assertThat(store.query(UUID.randomUUID(), 0)).isEmpty();
    }

    @Test
    void invalidRecordsAreRejected() {
        saveMission(alice);
        Map<String, Object> task = missionTask(alice);
        for (Map<String, Object> invalid : List.of(
                with(task, "title", ""),
                with(task, "title", null),
                with(task, "title", 5),
                with(task, "next_action", "yes"),
                with(task, "due_date", "tomorrow"),
                with(task, "mission_statement_id", "1"),
                with(task, "password_hash", "x"))) {
            assertRejected(InvalidRecordException.class, () -> save(alice, "task", invalid));
        }
        for (String recordId : List.of("", "1", alice + ":" + bob)) {
            assertRejected(InvalidRecordException.class, () -> save(alice, "task", recordId, task));
        }
        assertRejected(
                EmptyResultDataAccessException.class,
                () -> store.upsert(UUID.randomUUID(), new SyncRecord(
                        "context", UUID.randomUUID().toString(), 1, false, NOW, payload("name", "@home"))));
    }

    @ParameterizedTest
    @ValueSource(strings = {"appointment", "refresh_token", "processed_change", "TASK", "task; DROP TABLE task", ""})
    void otherTablesAreRejected(String table) {
        String id = UUID.randomUUID().toString();

        assertRejected(InvalidRecordException.class, () -> save(alice, table, id, Map.of()));
        assertRejected(InvalidRecordException.class, () -> store.findRecord(alice, table, id));
    }

    // Owner isolation (DG-2)

    @Test
    void usersCannotReadRecordsOfOthers() {
        saveMission(alice);
        String context = save(alice, "context", payload("name", "@home"));

        assertThat(store.query(bob, 0)).isEmpty();
        assertThat(store.findRecord(bob, "context", context)).isEmpty();
        assertThat(store.findRecord(bob, "mission_statement", alice.toString())).isEmpty();
        assertThat(store.findRecord(bob, "user_account", alice.toString())).isEmpty();
    }

    @Test
    void usersCannotOverwriteRecordsOfOthers() {
        saveMission(alice);
        saveMission(bob);
        String task = save(alice, "task", missionTask(alice));
        String context = save(alice, "context", payload("name", "@home"));
        String link = save(alice, "task_context", task + ":" + context, Map.of());
        List<SyncRecord> before = store.query(alice, 0);

        assertRejected(RecordOwnershipException.class, () -> save(bob, "task", task, missionTask(bob)));
        // The owner in the payload is not trusted either.
        assertRejected(
                RecordOwnershipException.class,
                () -> save(bob, "context", context, payload("name", "Mine", "owner_id", alice.toString())));
        assertRejected(RecordOwnershipException.class, () -> save(bob, "task_context", link, Map.of()));
        assertRejected(RecordOwnershipException.class, () -> saveMissionAs(bob, alice));
        assertRejected(
                RecordOwnershipException.class,
                () -> save(bob, "user_account", alice.toString(), find(bob, "user_account", bob.toString()).payload()));

        assertThat(store.query(alice, 0)).isEqualTo(before);
    }

    private void saveMissionAs(UUID user, UUID missionId) {
        save(user, "mission_statement", missionId.toString(),
                payload("current_version", 2, "last_updated", NOW_TEXT));
    }

    @Test
    void usersCannotReferToRecordsOfOthers() {
        saveMission(alice);
        saveMission(bob);
        String task = save(alice, "task", missionTask(alice));
        String area = save(alice, "focus_area", focusArea(alice));

        assertRejected(
                DataIntegrityViolationException.class,
                () -> save(bob, "time_spent_entry", timeSpent(task, 30)));
        assertRejected(
                DataIntegrityViolationException.class,
                () -> save(bob, "task",
                        with(with(missionTask(bob), "mission_statement_id", null), "focus_area_id", area)));
        assertRejected(DataIntegrityViolationException.class, () -> save(bob, "task", missionTask(alice)));
    }

    @Test
    void synchronizingAnAccountOnlyChangesItsProfile() {
        Map<String, Object> profile = find(alice, "user_account", alice.toString()).payload();
        assertThat(profile).doesNotContainKeys(
                "password_hash", "encrypted_data_key", "failed_login_attempts", "locked_until", "sync_version");

        Map<String, Object> changed = with(with(with(profile,
                "weekly_review_day", "Friday"), "last_review_at", NOW_TEXT), "email", "mallory@example.com");
        save(alice, "user_account", alice.toString(), changed);

        SyncRecord stored = store.query(alice, 0).getFirst();
        assertThat(stored.payload())
                .containsEntry("weekly_review_day", "Friday")
                .containsEntry("last_review_at", NOW_TEXT)
                .containsEntry("email", profile.get("email"));
        assertThat(accounts.findById(alice).orElseThrow().passwordHash()).isEqualTo("hash");
        assertRejected(
                InvalidRecordException.class,
                () -> store.upsert(alice, new SyncRecord("user_account", alice.toString(), 9, true, NOW, profile)));
    }

    // Versions

    @Test
    void versionsIncreasePerUser() {
        assertThat(store.currentVersion(alice)).isZero();
        assertThat(store.nextVersion(alice)).isEqualTo(1);
        assertThat(store.nextVersion(alice)).isEqualTo(2);
        assertThat(store.nextVersion(bob)).isEqualTo(1);
        assertThat(store.nextVersion(alice)).isEqualTo(3);
        assertThat(store.currentVersion(alice)).isEqualTo(3);
        assertRejected(EmptyResultDataAccessException.class, () -> store.nextVersion(UUID.randomUUID()));
    }

    /** Needs committed data, which it removes itself. */
    @Test
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    void concurrentRequestsGetDifferentVersions() throws Exception {
        try (ExecutorService executor = Executors.newFixedThreadPool(4)) {
            List<Callable<Long>> calls = new ArrayList<>();
            for (int i = 0; i < 100; i++) {
                calls.add(() -> store.nextVersion(alice));
            }
            List<Long> versions = new ArrayList<>();
            for (Future<Long> version : executor.invokeAll(calls)) {
                versions.add(version.get());
            }
            assertThat(versions)
                    .containsExactlyInAnyOrderElementsOf(LongStream.rangeClosed(1, 100).boxed().toList());
        } finally {
            jdbc.update("DELETE FROM user_account WHERE id IN (?, ?)", alice, bob);
        }
    }

    // Stores for IdentityService and SyncService

    @Test
    void accountsAreFoundByEmailInAnyCase() {
        UserAccount account = accounts.findByEmail(" " + alice.toString().toUpperCase() + "@EXAMPLE.com").orElseThrow();

        assertThat(account).isEqualTo(new UserAccount(
                alice, "Name", alice + "@example.com", "hash", AuthProvider.LOCAL, 0, null));
        assertThat(accounts.findById(alice)).contains(account);
        assertThat(accounts.findById(UUID.randomUUID())).isEmpty();
        assertRejected(
                DuplicateKeyException.class,
                () -> accounts.create(
                        UUID.randomUUID(), "Other", alice + "@example.COM", null, AuthProvider.GOOGLE, NOW));
        assertThat(jdbc.queryForObject(
                "SELECT count(DISTINCT encrypted_data_key) FROM user_account WHERE id IN (?, ?)",
                Integer.class, alice, bob)).isEqualTo(2);
    }

    @Test
    void refreshTokensAreRevokedOnceAndOnlyByTheirOwner() {
        String hash = UUID.randomUUID().toString();
        RefreshToken token = new RefreshToken(UUID.randomUUID(), alice, hash, NOW.plusSeconds(60), false, NOW);
        tokens.insert(token);

        assertThat(tokens.findByHash(hash)).contains(token);
        assertThat(tokens.findByHash("unknown")).isEmpty();
        assertThat(tokens.revoke(bob, hash)).isFalse();
        assertThat(tokens.revoke(alice, hash)).isTrue();
        assertThat(tokens.revoke(alice, hash)).isFalse();
        assertThat(tokens.findByHash(hash).orElseThrow().revoked()).isTrue();
    }

    @Test
    void processedChangesAreRememberedPerUser() {
        UUID change = UUID.randomUUID();
        assertThat(changes.findAppliedVersion(alice, change)).isEmpty();

        changes.record(alice, change, 7, NOW);

        assertThat(changes.findAppliedVersion(alice, change)).isEqualTo(Optional.of(7L));
        assertThat(changes.findAppliedVersion(bob, change)).isEmpty();
        assertRejected(DuplicateKeyException.class, () -> changes.record(alice, change, 8, NOW));
    }
}
