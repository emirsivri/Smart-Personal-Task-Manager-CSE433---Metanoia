package com.metanoia.sptm.api;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.tuple;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.metanoia.sptm.identity.AccountService;
import com.metanoia.sptm.identity.TokenService;
import com.metanoia.sptm.identity.UserProfile;
import java.time.Instant;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.stream.StreamSupport;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

/** Runs against the local PostgreSQL. Transactions are really committed, so the test deletes its rows itself. */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("integration-test")
class SyncControllerIntegrationTest {

    private static final String NOW = "2026-12-31T12:00:00.123Z";
    private static final String LATER = "2026-12-31T13:00:00.000Z";

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper json;

    @Autowired
    private JdbcTemplate jdbc;

    @Autowired
    private AccountService accounts;

    @Autowired
    private TokenService tokens;

    private User alice;
    private User bob;

    private record User(String id, String accessToken) {
    }

    private record Response(int status, JsonNode body) {

        List<String> acceptedIds() {
            return texts(body.get("acceptedIds"), null);
        }

        long serverVersion() {
            return body.get("serverVersion").asLong();
        }

        JsonNode conflicts() {
            return body.get("conflicts");
        }

        JsonNode changes() {
            return body.get("changes");
        }
    }

    @BeforeEach
    void createUsers() {
        alice = createUser();
        bob = createUser();
    }

    private User createUser() {
        UserProfile profile = accounts.register("Name", UUID.randomUUID() + "@example.com", "long enough");
        return new User(profile.id().toString(), tokens.issueTokens(profile.id()).accessToken());
    }

    @AfterEach
    void deleteUsers() {
        for (User user : List.of(alice, bob)) {
            for (String table : List.of(
                    "processed_change", "refresh_token", "task", "focus_area", "context", "inbox_item",
                    "mission_statement_version", "mission_statement")) {
                String owner = List.of("processed_change", "refresh_token").contains(table) ? "user_id" : "owner_id";
                // Deleting a task also deletes everything that belongs to it.
                jdbc.update("DELETE FROM " + table + " WHERE " + owner + " = ?::uuid", user.id());
            }
            jdbc.update("DELETE FROM user_account WHERE id = ?::uuid", user.id());
        }
    }

    // Requests

    private Response send(MockHttpServletRequestBuilder request, User user) throws Exception {
        if (user != null) {
            request.header(HttpHeaders.AUTHORIZATION, "Bearer " + user.accessToken());
        }
        MockHttpServletResponse response = mockMvc.perform(request).andReturn().getResponse();
        return new Response(response.getStatus(), json.readTree(response.getContentAsString()));
    }

    private Response pushJson(User user, String body) throws Exception {
        return send(
                MockMvcRequestBuilders.post("/sync/push").contentType(MediaType.APPLICATION_JSON).content(body), user);
    }

    private Response push(User user, List<Map<String, Object>> changes) throws Exception {
        return pushJson(user, json.writeValueAsString(Map.of("changes", changes)));
    }

    /** Pushes changes that must all be accepted without conflicts. */
    @SafeVarargs
    private Response pushAccepted(User user, Map<String, Object>... changes) throws Exception {
        Response response = push(user, List.of(changes));
        assertThat(response.status()).isEqualTo(200);
        assertThat(response.conflicts()).isEmpty();
        assertThat(response.acceptedIds()).containsExactlyElementsOf(changeIds(List.of(changes)));
        return response;
    }

    private static List<String> changeIds(List<Map<String, Object>> changes) {
        return changes.stream().map(change -> (String) change.get("changeId")).toList();
    }

    private Response pull(User user, Object since) throws Exception {
        return send(MockMvcRequestBuilders.get("/sync/pull").param("since", since.toString()), user);
    }

    private JsonNode pullOnly(User user, long since) throws Exception {
        JsonNode changes = pull(user, since).changes();
        assertThat(changes).hasSize(1);
        return changes.get(0);
    }

    private static List<String> texts(JsonNode array, String field) {
        return StreamSupport.stream(array.spliterator(), false)
                .map(element -> (field == null ? element : element.get(field)).asText())
                .toList();
    }

    private static void assertError(Response response, int status, String error) {
        assertThat(response.status()).isEqualTo(status);
        assertThat(response.body().fieldNames()).toIterable().containsExactlyInAnyOrder("error", "message");
        assertThat(response.body().get("error").asText()).isEqualTo(error);
    }

    // Changes as the clients send them

    private static String newId() {
        return UUID.randomUUID().toString();
    }

    private static Map<String, Object> change(
            String table, String recordId, String operation, long baseVersion, Map<String, Object> payload) {
        return Map.of(
                "changeId", newId(),
                "tableName", table,
                "recordId", recordId,
                "operation", operation,
                "baseVersion", baseVersion,
                "updatedAt", NOW,
                "payload", payload);
    }

    private static Map<String, Object> upsert(
            String table, String recordId, long baseVersion, Map<String, Object> payload) {
        return change(table, recordId, "UPSERT", baseVersion, payload);
    }

    private static Map<String, Object> with(Map<String, Object> map, String key, Object value) {
        Map<String, Object> changed = new HashMap<>(map);
        changed.put(key, value);
        return changed;
    }

    private static Map<String, Object> mission(User user) {
        return upsert("mission_statement", user.id(), 0, Map.of(
                "id", user.id(), "owner_id", user.id(), "current_version", 1, "last_updated", NOW,
                "updated_at", NOW, "version", 0, "deleted", false));
    }

    private static Map<String, Object> missionVersion(User user, String id, int versionNo, String text) {
        return upsert("mission_statement_version", id, 0, Map.of(
                "mission_statement_id", user.id(), "version_no", versionNo, "text", text, "created_at", NOW));
    }

    private static Map<String, Object> task(User user, String title) {
        Map<String, Object> payload = new HashMap<>(Map.of(
                "title", title, "description", "", "priority", "High", "status", "NotStarted",
                "next_action", false, "archived", false, "mission_statement_id", user.id()));
        for (String column : List.of("due_date", "location", "quadrant", "focus_area_id", "source_appointment_ref")) {
            payload.put(column, null);
        }
        return payload;
    }

    private static Map<String, Object> context(String id, long baseVersion, String name) {
        return upsert("context", id, baseVersion, Map.of("name", name));
    }

    // Protocol

    @Test
    void syncRequiresAnAccessToken() throws Exception {
        assertThat(pushJson(null, "{\"changes\":[]}").status()).isEqualTo(401);
        assertThat(pull(null, 0).status()).isEqualTo(401);
    }

    @Test
    void pushedRecordsArriveOnOtherDevices() throws Exception {
        String area = newId();
        String task = newId();
        String context = newId();
        List<Map<String, Object>> changes = List.of(
                mission(alice),
                missionVersion(alice, newId(), 1, "Live with purpose"),
                upsert("focus_area", area, 0, Map.of(
                        "mission_statement_id", alice.id(), "name", "Health", "description", "Body and mind")),
                upsert("task", task, 0, with(with(
                        task(alice, "Run 5 km"), "mission_statement_id", null), "focus_area_id", area)),
                upsert("subtask", newId(), 0, Map.of(
                        "task_id", task, "title", "Buy shoes", "status", "NotStarted", "position", 0)),
                upsert("checklist_item", newId(), 0, Map.of(
                        "task_id", task, "text", "Water bottle", "done", false, "position", 0)),
                context(context, 0, "@outside"),
                upsert("task_context", task + ":" + context, 0, Map.of("task_id", task, "context_id", context)));

        Response pushed = push(alice, changes);

        assertThat(pushed.status()).isEqualTo(200);
        assertThat(pushed.body().fieldNames()).toIterable()
                .containsExactlyInAnyOrder("acceptedIds", "serverVersion", "conflicts");
        assertThat(pushed.acceptedIds()).containsExactlyElementsOf(changeIds(changes));
        assertThat(pushed.conflicts()).isEmpty();
        assertThat(pushed.serverVersion()).isEqualTo(changes.size());

        Response pulled = pull(alice, 0);
        assertThat(pulled.status()).isEqualTo(200);
        assertThat(pulled.body().fieldNames()).toIterable()
                .containsExactlyInAnyOrder("serverVersion", "fullResyncRequired", "changes");
        assertThat(pulled.serverVersion()).isEqualTo(pushed.serverVersion());
        assertThat(pulled.body().get("fullResyncRequired").asBoolean()).isFalse();
        assertThat(pulled.changes()).hasSameSizeAs(changes);
        for (int i = 0; i < changes.size(); i++) {
            JsonNode received = pulled.changes().get(i);
            Map<String, Object> sent = changes.get(i);
            assertThat(received.fieldNames()).toIterable().containsExactlyInAnyOrder(
                    "tableName", "recordId", "version", "deleted", "updatedAt", "payload");
            assertThat(received.get("tableName").asText()).isEqualTo(sent.get("tableName"));
            assertThat(received.get("recordId").asText()).isEqualTo(sent.get("recordId"));
            assertThat(received.get("version").asLong()).isEqualTo(i + 1);
            assertThat(received.get("deleted").asBoolean()).isFalse();
            assertThat(received.get("updatedAt").asText()).isEqualTo(NOW);
            Map<String, Object> expected = new HashMap<>(payloadOf(sent));
            // Set by the server
            expected.remove("version");
            assertThat(payloadOf(received)).containsAllEntriesOf(expected)
                    .containsEntry("owner_id", alice.id())
                    .containsEntry("version", i + 1);
        }

        assertThat(pull(alice, pushed.serverVersion()).changes()).isEmpty();
        assertThat(pull(alice, 6).changes()).hasSize(2);
        assertThat(send(MockMvcRequestBuilders.get("/sync/pull"), alice).changes()).hasSameSizeAs(changes);
    }

    @SuppressWarnings("unchecked")
    private Map<String, Object> payloadOf(Map<String, Object> change) {
        return (Map<String, Object>) change.get("payload");
    }

    @SuppressWarnings("unchecked")
    private Map<String, Object> payloadOf(JsonNode change) {
        return json.convertValue(change.get("payload"), Map.class);
    }

    @Test
    void repeatedPushesAreAcceptedWithoutEffect() throws Exception {
        Map<String, Object> change = context(newId(), 0, "@home");
        Response first = pushAccepted(alice, change);

        Response second = pushAccepted(alice, change);

        assertThat(second.serverVersion()).isEqualTo(first.serverVersion()).isEqualTo(1);
        assertThat(pull(alice, 0).changes()).hasSize(1);
    }

    /** The response to the first push is lost, so the device still has the old version when it edits again. */
    @Test
    void deviceDoesNotConflictWithItsOwnRepeatedPush() throws Exception {
        String id = newId();
        Map<String, Object> first = context(id, 0, "@home");
        pushAccepted(alice, first);

        pushAccepted(alice, first, context(id, 0, "@garden"));

        assertThat(payloadOf(pullOnly(alice, 0))).containsEntry("name", "@garden");
    }

    @Test
    void repeatedPushDoesNotHideAChangeOfAnotherDevice() throws Exception {
        String id = newId();
        Map<String, Object> first = context(id, 0, "@home");
        pushAccepted(alice, first);
        pushAccepted(alice, context(id, 1, "@other device"));

        Response response = push(alice, List.of(first, context(id, 0, "@garden")));

        assertThat(response.acceptedIds()).containsExactly((String) first.get("changeId"));
        assertThat(response.conflicts()).hasSize(1);
        assertThat(payloadOf(pullOnly(alice, 0))).containsEntry("name", "@other device");
    }

    @Test
    void severalOfflineEditsOfOneRecordAreAccepted() throws Exception {
        String task = newId();
        pushAccepted(alice, mission(alice));

        Response created = pushAccepted(alice,
                upsert("task", task, 0, task(alice, "Draft")),
                upsert("task", task, 0, task(alice, "Final")));
        assertThat(payloadOf(pullOnly(alice, 1))).containsEntry("title", "Final");

        long base = created.serverVersion();
        Response edited = pushAccepted(alice,
                upsert("task", task, base, task(alice, "Better")),
                upsert("task", task, base, task(alice, "Best")),
                change("task", task, "DELETE", base, task(alice, "Best")));
        assertThat(edited.serverVersion()).isEqualTo(base + 3);
        assertThat(pullOnly(alice, base).get("deleted").asBoolean()).isTrue();
    }

    @Test
    void outdatedChangesAreReturnedAsConflicts() throws Exception {
        String id = newId();
        String other = newId();
        pushAccepted(alice, context(id, 0, "@home"));
        pushAccepted(alice, context(id, 1, "@device 1"));
        Map<String, Object> outdated = context(id, 1, "@device 2");
        Map<String, Object> outdatedToo = context(id, 1, "@device 2 again");
        Map<String, Object> unrelated = context(other, 0, "@office");

        Response response = push(alice, List.of(outdated, outdatedToo, unrelated));

        assertThat(response.status()).isEqualTo(200);
        assertThat(response.acceptedIds()).containsExactly((String) unrelated.get("changeId"));
        assertThat(texts(response.conflicts(), "changeId"))
                .containsExactly((String) outdated.get("changeId"), (String) outdatedToo.get("changeId"));
        JsonNode conflict = response.conflicts().get(0);
        assertThat(conflict.fieldNames()).toIterable()
                .containsExactlyInAnyOrder("changeId", "tableName", "recordId", "serverRecord");
        assertThat(conflict.get("tableName").asText()).isEqualTo("context");
        assertThat(conflict.get("recordId").asText()).isEqualTo(id);
        // The server record is exactly what a pull returns.
        assertThat(conflict.get("serverRecord")).isEqualTo(pull(alice, 0).changes().get(0));
        assertThat(payloadOf(conflict.get("serverRecord"))).containsEntry("name", "@device 1");
        assertThat(jdbc.queryForObject(
                "SELECT count(*) FROM processed_change WHERE change_id = ?::uuid",
                Integer.class, outdated.get("changeId"))).isZero();

        // The client rebases the same change if its edit is the newer one.
        pushAccepted(alice, with(outdated, "baseVersion", conflict.get("serverRecord").get("version").asLong()));
        assertThat(texts(pull(alice, 3).changes(), "recordId")).containsExactly(id);
    }

    @Test
    void ofSeveralConcurrentEditsOnlyOneIsAccepted() throws Exception {
        String id = newId();
        pushAccepted(alice, context(id, 0, "@home"));
        int accepted = 0;
        int conflicts = 0;
        try (ExecutorService executor = Executors.newFixedThreadPool(4)) {
            List<Callable<Response>> calls = new ArrayList<>();
            for (int i = 0; i < 8; i++) {
                Map<String, Object> change = context(id, 1, "@device " + i);
                calls.add(() -> push(alice, List.of(change)));
            }
            for (Future<Response> response : executor.invokeAll(calls)) {
                accepted += response.get().acceptedIds().size();
                conflicts += response.get().conflicts().size();
            }
        }

        assertThat(accepted).isEqualTo(1);
        assertThat(conflicts).isEqualTo(7);
    }

    @Test
    void concurrentMissionStatementVersionsAreBothKept() throws Exception {
        String first = newId();
        String second = newId();
        String third = newId();
        pushAccepted(alice, mission(alice), missionVersion(alice, first, 1, "From device 1"));

        pushAccepted(alice,
                missionVersion(alice, second, 1, "From device 2"),
                missionVersion(alice, third, 2, "Also from device 2"));

        JsonNode changes = pull(alice, 1).changes();
        assertThat(texts(changes, "recordId")).containsExactly(first, second, third);
        assertThat(StreamSupport.stream(changes.spliterator(), false).map(this::payloadOf))
                .extracting(payload -> payload.get("version_no"), payload -> payload.get("text"))
                .containsExactly(
                        tuple(1, "From device 1"),
                        tuple(2, "From device 2"),
                        tuple(3, "Also from device 2"));

        // A later change with the number of the device does not collide with the first version.
        pushAccepted(alice, with(missionVersion(alice, second, 1, "Corrected"), "baseVersion", 3));
        assertThat(payloadOf(pullOnly(alice, 4))).containsEntry("version_no", 2).containsEntry("text", "Corrected");
    }

    @Test
    void deletionsReachOtherDevices() throws Exception {
        String id = newId();
        pushAccepted(alice, context(id, 0, "@home"));

        pushAccepted(alice, with(change("context", id, "DELETE", 1, Map.of("name", "@home")), "updatedAt", LATER));

        JsonNode tombstone = pullOnly(alice, 1);
        assertThat(tombstone.get("recordId").asText()).isEqualTo(id);
        assertThat(tombstone.get("deleted").asBoolean()).isTrue();
        assertThat(tombstone.get("version").asLong()).isEqualTo(2);
        assertThat(Instant.parse(tombstone.get("updatedAt").asText()))
                .isEqualTo(Instant.parse(LATER));
        assertThat(payloadOf(tombstone)).containsEntry("deleted", true).containsEntry("updated_at", LATER);
    }

    // Invalid requests

    @Test
    void oneInvalidChangeUndoesTheWholePush() throws Exception {
        Map<String, Object> valid = context(newId(), 0, "@home");
        Map<String, Object> archived = with(task(alice, "Secret title"), "archived", true);

        for (Map<String, Object> invalid : List.of(
                upsert("appointment", newId(), 0, Map.of("title", "Doctor")),
                upsert("refresh_token", newId(), 0, Map.of()),
                upsert("context", "1", 0, Map.of("name", "@home")),
                upsert("context", newId(), 0, Map.of()),
                upsert("task", newId(), 0, archived))) {
            Response response = push(alice, List.of(mission(alice), valid, invalid));

            assertError(response, 400, "INVALID_REQUEST");
            assertThat(response.body().toString()).doesNotContain("Secret title");
        }
        Response pulled = pull(alice, 0);
        assertThat(pulled.changes()).isEmpty();
        assertThat(pulled.serverVersion()).isZero();
        pushAccepted(alice, valid);
    }

    @ParameterizedTest
    @ValueSource(strings = {
        "{}",
        "{\"changes\":[null]}",
        "{\"changes\":[{}]}",
        "{\"changes\":[{\"changeId\":\"1\"}]}",
        "{\"changes\":[{\"operation\":\"MERGE\"}]}"
    })
    void malformedPushesAreRejected(String body) throws Exception {
        assertError(pushJson(alice, body), 400, "INVALID_REQUEST");
    }

    @ParameterizedTest
    @ValueSource(strings = {"-1", "x"})
    void invalidVersionsAreRejected(String since) throws Exception {
        assertError(pull(alice, since), 400, "INVALID_REQUEST");
    }

    // Privacy (DG-2)

    @Test
    void usersCannotReadOrOverwriteRecordsOfOthers() throws Exception {
        String task = newId();
        Map<String, Object> change = upsert("task", task, 0, task(alice, "Mine"));
        pushAccepted(alice, mission(alice), change);
        JsonNode before = pull(alice, 0).body();

        assertThat(pull(bob, 0).changes()).isEmpty();
        Response response = push(bob, List.of(
                mission(bob), upsert("task", task, 2, with(task(bob, "Stolen"), "owner_id", alice.id()))));
        assertError(response, 403, "FORBIDDEN");
        assertThat(response.body().toString()).doesNotContain(alice.id()).doesNotContain("Mine");
        assertError(push(bob, List.of(mission(alice))), 403, "FORBIDDEN");
        // The id of a change that someone else has pushed
        assertError(push(bob, List.of(with(
                context(newId(), 0, "@home"), "changeId", change.get("changeId")))), 400, "INVALID_REQUEST");

        assertThat(pull(alice, 0).body()).isEqualTo(before);
        assertThat(pull(bob, 0).changes()).isEmpty();
    }

    /** The owner is always the user of the access token. */
    @Test
    void ownerInThePayloadIsIgnored() throws Exception {
        pushAccepted(bob, upsert("context", newId(), 0, Map.of("name", "@home", "owner_id", alice.id())));

        assertThat(pull(alice, 0).changes()).isEmpty();
        assertThat(payloadOf(pullOnly(bob, 0))).containsEntry("owner_id", bob.id());
    }

    @Test
    void pushedTextsAreEncryptedInTheDatabase() throws Exception {
        pushAccepted(alice,
                mission(alice),
                missionVersion(alice, newId(), 1, "PLAIN mission"),
                upsert("task", newId(), 0, task(alice, "PLAIN title")));

        for (String column : List.of("task.title", "mission_statement_version.text")) {
            String table = column.substring(0, column.indexOf('.'));
            assertThat(jdbc.queryForObject(
                    "SELECT " + column + " FROM " + table + " WHERE owner_id = ?::uuid", String.class, alice.id()))
                    .isBase64()
                    .doesNotContain("PLAIN");
        }
    }
}
