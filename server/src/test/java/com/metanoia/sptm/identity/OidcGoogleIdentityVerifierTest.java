package com.metanoia.sptm.identity;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import io.jsonwebtoken.Jwts;
import java.security.KeyPair;
import java.security.interfaces.RSAPublicKey;
import java.time.Instant;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.springframework.security.oauth2.jwt.JwtException;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;

/** Uses a key pair of its own instead of the one of Google. */
class OidcGoogleIdentityVerifierTest {

    private static final String CLIENT_ID = "sptm.apps.googleusercontent.com";
    private static final KeyPair KEYS = Jwts.SIG.RS256.keyPair().build();

    private final GoogleIdentityVerifier verifier = new OidcGoogleIdentityVerifier(
            CLIENT_ID, NimbusJwtDecoder.withPublicKey((RSAPublicKey) KEYS.getPublic()).build());

    private static Map<String, Object> claims() {
        return Map.of(
                "iss", "https://accounts.google.com",
                "aud", CLIENT_ID,
                "sub", "12345",
                "email", "ada@example.com",
                "email_verified", true,
                "name", "Ada",
                "exp", Instant.now().getEpochSecond() + 3600);
    }

    /** @param value null to leave out the claim */
    private static Map<String, Object> claimsWith(String claim, Object value) {
        Map<String, Object> changed = new HashMap<>(claims());
        changed.put(claim, value);
        if (value == null) {
            changed.remove(claim);
        }
        return changed;
    }

    private static String token(Map<String, Object> claims, KeyPair keys) {
        return Jwts.builder().claims(claims).signWith(keys.getPrivate(), Jwts.SIG.RS256).compact();
    }

    private void assertInvalid(String token) {
        assertThatThrownBy(() -> verifier.verify(token)).isInstanceOf(InvalidTokenException.class);
    }

    @Test
    void validTokensAreAccepted() {
        VerifiedGoogleIdentity identity = new VerifiedGoogleIdentity("12345", "ada@example.com", "Ada");

        assertThat(verifier.verify(token(claims(), KEYS))).isEqualTo(identity);
        assertThat(verifier.verify(token(claimsWith("iss", "accounts.google.com"), KEYS))).isEqualTo(identity);
        assertThat(verifier.verify(token(claimsWith("name", null), KEYS)).name()).isEqualTo("ada@example.com");
    }

    @Test
    void tokensWithWrongClaimsAreRejected() {
        for (Map<String, Object> claims : List.of(
                claimsWith("iss", "https://accounts.example.com"),
                claimsWith("iss", null),
                claimsWith("aud", "another-app"),
                claimsWith("aud", null),
                claimsWith("sub", null),
                claimsWith("email", null),
                claimsWith("email_verified", false),
                claimsWith("email_verified", null),
                claimsWith("exp", Instant.now().getEpochSecond() - 3600),
                claimsWith("exp", null))) {
            assertInvalid(token(claims, KEYS));
        }
    }

    @Test
    void tokensThatGoogleDidNotSignAreRejected() {
        assertInvalid(token(claims(), Jwts.SIG.RS256.keyPair().build()));
        assertInvalid(Jwts.builder().claims(claims()).compact());
        assertInvalid("not a token");
    }

    @ParameterizedTest
    @NullAndEmptySource
    void withoutClientIdNothingIsVerified(String clientId) {
        GoogleIdentityVerifier unconfigured = new OidcGoogleIdentityVerifier(clientId, token -> {
            throw new AssertionError("Must not be called");
        });

        assertThatThrownBy(() -> unconfigured.verify("token")).isInstanceOf(GoogleSignInNotConfiguredException.class);
    }

    @Test
    void unreachableKeysDoNotMakeATokenInvalid() {
        GoogleIdentityVerifier offline = new OidcGoogleIdentityVerifier(CLIENT_ID, token -> {
            throw new JwtException("No connection");
        });

        assertThatThrownBy(() -> offline.verify("token")).isInstanceOf(GoogleUnavailableException.class);
    }
}
