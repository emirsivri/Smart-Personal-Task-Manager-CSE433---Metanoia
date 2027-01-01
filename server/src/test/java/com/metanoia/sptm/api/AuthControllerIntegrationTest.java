package com.metanoia.sptm.api;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.metanoia.sptm.identity.GoogleIdentityVerifier;
import com.metanoia.sptm.identity.GoogleSignInNotConfiguredException;
import com.metanoia.sptm.identity.InvalidTokenException;
import com.metanoia.sptm.identity.VerifiedGoogleIdentity;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import org.junit.jupiter.api.AfterEach;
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
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

/** Runs against the local PostgreSQL. Transactions are really committed, so the test deletes its account itself. */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("integration-test")
class AuthControllerIntegrationTest {

    private static final String PASSWORD = "correct horse";

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper json;

    @Autowired
    private JdbcTemplate jdbc;

    @MockitoBean
    private GoogleIdentityVerifier google;

    private final String email = UUID.randomUUID() + "@example.com";

    @AfterEach
    void deleteAccount() {
        jdbc.update("DELETE FROM refresh_token WHERE user_id IN (SELECT id FROM user_account WHERE email = ?)", email);
        jdbc.update("DELETE FROM user_account WHERE email = ?", email);
    }

    private record Response(int status, JsonNode body) {

        String text(String field) {
            return body.get(field).asText();
        }
    }

    private Response post(String path, Object body) throws Exception {
        return post(path, body, null);
    }

    private Response post(String path, Object body, String accessToken) throws Exception {
        MockHttpServletRequestBuilder request = MockMvcRequestBuilders.post(path)
                .contentType(MediaType.APPLICATION_JSON)
                .content(body instanceof String text ? text : json.writeValueAsString(body));
        if (accessToken != null) {
            request.header(HttpHeaders.AUTHORIZATION, "Bearer " + accessToken);
        }
        MockHttpServletResponse response = mockMvc.perform(request).andReturn().getResponse();
        return new Response(response.getStatus(), json.readTree(response.getContentAsString()));
    }

    private Response register() throws Exception {
        return post("/auth/register", Map.of("name", "Ada", "email", email, "password", PASSWORD));
    }

    private Response login(String password) throws Exception {
        return post("/auth/login", Map.of("email", email, "password", password));
    }

    private Response refresh(String refreshToken) throws Exception {
        return post("/auth/refresh", Map.of("refreshToken", refreshToken));
    }

    private static void assertError(Response response, int status, String error) {
        assertThat(response.status()).isEqualTo(status);
        assertThat(response.body().fieldNames()).toIterable().containsExactlyInAnyOrder("error", "message");
        assertThat(response.text("error")).isEqualTo(error);
        assertThat(response.text("message")).isNotBlank();
    }

    /** Exact field names, so that a hash or key can never slip in. */
    private void assertSignedIn(Response response, int status, String authProvider) {
        assertThat(response.status()).isEqualTo(status);
        assertThat(response.body().fieldNames()).toIterable()
                .containsExactlyInAnyOrder("user", "accessToken", "refreshToken");
        JsonNode user = response.body().get("user");
        assertThat(user.fieldNames()).toIterable().containsExactlyInAnyOrder("id", "name", "email", "authProvider");
        assertThat(user.get("email").asText()).isEqualTo(email);
        assertThat(user.get("authProvider").asText()).isEqualTo(authProvider);
    }

    @Test
    void registerLoginRefreshLogout() throws Exception {
        Response registered = register();
        assertSignedIn(registered, 201, "LOCAL");

        Response loggedIn = login(PASSWORD);
        assertSignedIn(loggedIn, 200, "LOCAL");
        assertThat(loggedIn.body().get("user")).isEqualTo(registered.body().get("user"));

        Response refreshed = refresh(loggedIn.text("refreshToken"));
        assertThat(refreshed.status()).isEqualTo(200);
        assertThat(refreshed.body().fieldNames()).toIterable()
                .containsExactlyInAnyOrder("accessToken", "refreshToken");
        assertError(refresh(loggedIn.text("refreshToken")), 401, "INVALID_TOKEN");

        Map<String, String> body = Map.of("refreshToken", refreshed.text("refreshToken"));
        assertThat(post("/auth/logout", body).status()).isEqualTo(401);
        assertThat(post("/auth/logout", body, "forged").status()).isEqualTo(401);
        assertThat(post("/auth/logout", body, refreshed.text("accessToken")).status()).isEqualTo(204);
        assertError(refresh(refreshed.text("refreshToken")), 401, "INVALID_TOKEN");
        // Logging out one client leaves the others signed in.
        assertThat(refresh(registered.text("refreshToken")).status()).isEqualTo(200);
    }

    @Test
    void accessTokensOpenTheOtherEndpoints() throws Exception {
        String accessToken = register().text("accessToken");

        // There is no such endpoint, but the request gets past the security rules.
        assertThat(post("/sync/unknown", Map.of()).status()).isEqualTo(401);
        assertError(post("/sync/unknown", Map.of(), accessToken), 404, "NOT_FOUND");
    }

    @Test
    void emailAddressesCannotBeRegisteredTwice() throws Exception {
        register();

        assertError(
                post("/auth/register",
                        Map.of("name", "Other", "email", email.toUpperCase(), "password", "long enough")),
                409, "EMAIL_ALREADY_IN_USE");
    }

    @ParameterizedTest
    @ValueSource(strings = {
        "{}",
        "{",
        "",
        "{\"name\":\" \",\"email\":\"ada@example.com\",\"password\":\"long enough\"}",
        "{\"name\":\"Ada\",\"email\":\"ada\",\"password\":\"long enough\"}",
        "{\"name\":\"Ada\",\"email\":\"ada@example.com\",\"password\":\"7 chars\"}"
    })
    void invalidRegistrationsAreRejected(String body) throws Exception {
        Response response = post("/auth/register", body);

        assertError(response, 400, "INVALID_REQUEST");
        assertThat(response.text("message")).doesNotContain("7 chars").doesNotContain("Exception");
    }

    @ParameterizedTest
    @ValueSource(strings = {"/auth/login", "/auth/google", "/auth/refresh"})
    void emptyBodiesAreRejected(String path) throws Exception {
        assertError(post(path, "{}"), 400, "INVALID_REQUEST");
    }

    @Test
    void fiveWrongPasswordsLockTheAccountUntilTheLockExpires() throws Exception {
        register();
        for (int i = 0; i < 5; i++) {
            assertError(login("wrong horse"), 401, "INVALID_CREDENTIALS");
        }
        assertError(login(PASSWORD), 423, "ACCOUNT_LOCKED");
        assertThat(jdbc.queryForObject(
                "SELECT locked_until BETWEEN now() + interval '14 minutes' AND now() + interval '16 minutes' "
                        + "FROM user_account WHERE email = ?", Boolean.class, email)).isTrue();

        expireLock();
        assertError(login("wrong horse"), 401, "INVALID_CREDENTIALS");
        assertThat(failedLogins()).isEqualTo(1);

        assertSignedIn(login(PASSWORD), 200, "LOCAL");
        assertThat(failedLogins()).isZero();
    }

    private void expireLock() {
        jdbc.update("UPDATE user_account SET locked_until = now() - interval '1 second' WHERE email = ?", email);
    }

    private int failedLogins() {
        return jdbc.queryForObject(
                "SELECT failed_login_attempts FROM user_account WHERE email = ?", Integer.class, email);
    }

    @Test
    void onlyOneOfSeveralConcurrentRefreshesSucceeds() throws Exception {
        String refreshToken = register().text("refreshToken");
        List<Integer> statuses = new ArrayList<>();
        try (ExecutorService executor = Executors.newFixedThreadPool(4)) {
            Callable<Response> call = () -> refresh(refreshToken);
            for (Future<Response> response : executor.invokeAll(List.of(call, call, call, call))) {
                statuses.add(response.get().status());
            }
        }

        assertThat(statuses).containsExactlyInAnyOrder(200, 401, 401, 401);
    }

    @Test
    void googleSignInCreatesAnAccountOnce() throws Exception {
        when(google.verify("valid")).thenReturn(new VerifiedGoogleIdentity("1", email, "Ada"));

        Response first = post("/auth/google", Map.of("idToken", "valid"));
        Response second = post("/auth/google", Map.of("idToken", "valid"));

        assertSignedIn(first, 200, "GOOGLE");
        assertThat(second.body().get("user")).isEqualTo(first.body().get("user"));
        assertError(login(PASSWORD), 401, "INVALID_CREDENTIALS");
    }

    @Test
    void googleSignInCanFail() throws Exception {
        when(google.verify(any()))
                .thenThrow(new InvalidTokenException())
                .thenThrow(new GoogleSignInNotConfiguredException())
                .thenThrow(new IllegalStateException("internal details"));

        assertError(post("/auth/google", Map.of("idToken", "x")), 401, "INVALID_TOKEN");
        assertError(post("/auth/google", Map.of("idToken", "x")), 503, "GOOGLE_SIGN_IN_NOT_CONFIGURED");
        Response unexpected = post("/auth/google", Map.of("idToken", "x"));
        assertError(unexpected, 500, "INTERNAL_SERVER_ERROR");
        assertThat(unexpected.text("message")).doesNotContain("internal details");
    }
}
