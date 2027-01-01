package com.metanoia.sptm.identity;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatIllegalArgumentException;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.metanoia.sptm.config.SptmProperties;
import com.metanoia.sptm.persistence.RefreshToken;
import com.metanoia.sptm.persistence.UserAccount.AuthProvider;
import com.metanoia.sptm.security.AuthenticatedUser;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Duration;
import java.util.Base64;
import java.util.HexFormat;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

class TokenServiceTest {

    private static final String SECRET = "a-secret-that-is-only-used-by-this-test";

    private final TestClock clock = new TestClock();
    private final InMemoryRefreshTokenStore tokens = new InMemoryRefreshTokenStore();
    private final InMemoryUserAccountStore accounts = new InMemoryUserAccountStore();
    private final TokenService service = service(SECRET);
    private final UUID user = UUID.randomUUID();

    private TokenService service(String secret) {
        SptmProperties properties = new SptmProperties(new SptmProperties.Jwt(secret, 15, 30), null, null);
        return new TokenService(properties, tokens, accounts, clock);
    }

    @BeforeEach
    void createAccount() {
        accounts.create(user, "Ada", "ada@example.com", "hash", AuthProvider.LOCAL, clock.instant());
    }

    private void assertInvalid(String accessToken) {
        assertThatThrownBy(() -> service.validate(accessToken)).isInstanceOf(InvalidTokenException.class);
    }

    private void assertNotRefreshed(String refreshToken) {
        assertThatThrownBy(() -> service.refresh(refreshToken)).isInstanceOf(InvalidTokenException.class);
    }

    private static String base64(String text) {
        return Base64.getUrlEncoder().withoutPadding().encodeToString(text.getBytes(StandardCharsets.UTF_8));
    }

    @Test
    void accessTokenHasTheSpecifiedClaims() throws Exception {
        String token = service.issueTokens(user).accessToken();

        String[] parts = token.split("\\.");
        ObjectMapper json = new ObjectMapper();
        JsonNode claims = json.readTree(Base64.getUrlDecoder().decode(parts[1]));
        assertThat(json.readTree(Base64.getUrlDecoder().decode(parts[0])).get("alg").asText()).isEqualTo("HS256");
        assertThat(claims.get("sub").asText()).isEqualTo(user.toString());
        assertThat(claims.get("role").asText()).isEqualTo("USER");
        assertThat(claims.get("iat").asLong()).isEqualTo(clock.instant().getEpochSecond());
        assertThat(claims.get("exp").asLong()).isEqualTo(clock.instant().getEpochSecond() + 15 * 60);
        assertThat(service.validate(token)).isEqualTo(new AuthenticatedUser(user, "USER"));
    }

    @Test
    void accessTokenExpiresAfter15Minutes() {
        String token = service.issueTokens(user).accessToken();

        clock.advance(Duration.ofMinutes(15).minusSeconds(1));
        assertThat(service.validate(token).userId()).isEqualTo(user);
        clock.advance(Duration.ofSeconds(2));
        assertInvalid(token);
    }

    @Test
    void forgedAccessTokensAreRejected() {
        String[] parts = service.issueTokens(user).accessToken().split("\\.");
        String otherUser = base64("{\"sub\":\"" + UUID.randomUUID() + "\",\"role\":\"USER\",\"exp\":9999999999}");

        assertInvalid(parts[0] + "." + otherUser + "." + parts[2]);
        assertInvalid(base64("{\"alg\":\"none\"}") + "." + otherUser + ".");
        assertInvalid(service("another-secret-that-is-long-enough-too").issueTokens(user).accessToken());
    }

    @ParameterizedTest
    @ValueSource(strings = {"", "abc", "a.b.c"})
    void malformedAccessTokensAreRejected(String token) {
        assertInvalid(token);
    }

    @Test
    void onlyTheHashOfARefreshTokenIsStored() throws Exception {
        String token = service.issueTokens(user).refreshToken();

        assertThat(Base64.getUrlDecoder().decode(token)).hasSize(32);
        String hash = HexFormat.of().formatHex(
                MessageDigest.getInstance("SHA-256").digest(token.getBytes(StandardCharsets.UTF_8)));
        RefreshToken stored = tokens.tokens.values().iterator().next();
        assertThat(stored).isEqualTo(new RefreshToken(
                stored.id(), user, hash, clock.instant().plus(Duration.ofDays(30)), false, clock.instant()));
    }

    @Test
    void refreshTokensCanBeUsedOnce() {
        String first = service.issueTokens(user).refreshToken();

        TokenPair second = service.refresh(first);

        assertThat(service.validate(second.accessToken()).userId()).isEqualTo(user);
        assertNotRefreshed(first);
        assertThat(service.refresh(second.refreshToken()).refreshToken()).isNotIn(first, second.refreshToken());
    }

    @Test
    void unusableRefreshTokensAreRejected() {
        assertNotRefreshed("unknown");
        String expired = service.issueTokens(user).refreshToken();
        clock.advance(Duration.ofDays(30));
        assertNotRefreshed(expired);
        String orphaned = service.issueTokens(user).refreshToken();
        accounts.accounts.clear();
        assertNotRefreshed(orphaned);
    }

    @Test
    void usersCanOnlyRevokeTheirOwnTokens() {
        String token = service.issueTokens(user).refreshToken();

        service.revoke("unknown", user);
        service.revoke(token, UUID.randomUUID());
        String next = service.refresh(token).refreshToken();

        service.revoke(next, user);
        assertNotRefreshed(next);
    }

    @Test
    void shortSecretsAreRejectedWithoutRepeatingThem() {
        String tooShort = "x".repeat(31);

        assertThatIllegalArgumentException()
                .isThrownBy(() -> service(tooShort))
                .withMessageContaining("32 bytes")
                .withMessageNotContaining(tooShort);
        // 16 characters, but 32 bytes
        assertThat(service("ü".repeat(16)).issueTokens(user).accessToken()).isNotEmpty();
    }
}
