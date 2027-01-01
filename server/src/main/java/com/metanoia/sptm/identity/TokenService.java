package com.metanoia.sptm.identity;

import com.metanoia.sptm.config.SptmProperties;
import com.metanoia.sptm.persistence.RefreshToken;
import com.metanoia.sptm.persistence.RefreshTokenStore;
import com.metanoia.sptm.persistence.UserAccountStore;
import com.metanoia.sptm.security.AuthenticatedUser;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Base64;
import java.util.Date;
import java.util.HexFormat;
import java.util.UUID;
import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Issues and checks the tokens of signed-in clients (SDD 3.5.1). Access tokens are signed JWTs that are checked without
 * the database. Refresh tokens are random, can be used once and are stored as a hash.
 */
@Service
public class TokenService {

    private static final String ROLE_CLAIM = "role";
    private static final String USER_ROLE = "USER";
    private static final int MIN_SECRET_BYTES = 32;
    private static final int REFRESH_TOKEN_BYTES = 32;

    private final RefreshTokenStore refreshTokens;
    private final UserAccountStore accounts;
    private final Clock clock;
    private final SecretKey signingKey;
    private final Duration accessTtl;
    private final Duration refreshTtl;
    private final SecureRandom random = new SecureRandom();

    /** @throws IllegalArgumentException if the signing secret is too short for HMAC-SHA256 */
    public TokenService(
            SptmProperties properties, RefreshTokenStore refreshTokens, UserAccountStore accounts, Clock clock) {
        this.refreshTokens = refreshTokens;
        this.accounts = accounts;
        this.clock = clock;
        SptmProperties.Jwt jwt = properties.jwt();
        this.signingKey = signingKey(jwt.secret());
        this.accessTtl = Duration.ofMinutes(jwt.accessTtlMinutes());
        this.refreshTtl = Duration.ofDays(jwt.refreshTtlDays());
    }

    private static SecretKey signingKey(String secret) {
        byte[] bytes = secret == null ? new byte[0] : secret.getBytes(StandardCharsets.UTF_8);
        if (bytes.length < MIN_SECRET_BYTES) {
            throw new IllegalArgumentException("sptm.jwt.secret must be at least " + MIN_SECRET_BYTES + " bytes long");
        }
        return new SecretKeySpec(bytes, "HmacSHA256");
    }

    /** Signs in a user whose identity has been verified. */
    public TokenPair issueTokens(UUID userId) {
        Instant now = clock.instant();
        String accessToken = Jwts.builder()
                .subject(userId.toString())
                .claim(ROLE_CLAIM, USER_ROLE)
                .issuedAt(Date.from(now))
                .expiration(Date.from(now.plus(accessTtl)))
                .signWith(signingKey, Jwts.SIG.HS256)
                .compact();
        String refreshToken = newRefreshToken();
        refreshTokens.insert(new RefreshToken(
                UUID.randomUUID(), userId, hash(refreshToken), now.plus(refreshTtl), false, now));
        return new TokenPair(accessToken, refreshToken);
    }

    /** @throws InvalidTokenException if the access token is malformed, expired or not signed by this server */
    public AuthenticatedUser validate(String accessToken) {
        try {
            Claims claims = Jwts.parser()
                    .verifyWith(signingKey)
                    .clock(() -> Date.from(clock.instant()))
                    .build()
                    .parseSignedClaims(accessToken)
                    .getPayload();
            return new AuthenticatedUser(
                    UUID.fromString(claims.getSubject()), claims.get(ROLE_CLAIM, String.class));
        } catch (JwtException | IllegalArgumentException e) {
            throw new InvalidTokenException();
        }
    }

    /**
     * Exchanges a refresh token for new tokens. Of concurrent calls with the same token, only one succeeds.
     *
     * @throws InvalidTokenException if the token is unknown, expired or revoked, or its account no longer exists
     */
    @Transactional
    public TokenPair refresh(String refreshToken) {
        RefreshToken stored = refreshTokens.findByHash(hash(refreshToken)).orElseThrow(InvalidTokenException::new);
        boolean usable = clock.instant().isBefore(stored.expiresAt())
                && accounts.findById(stored.userId()).isPresent()
                // Last, because it has an effect. It is false for tokens that are already revoked.
                && refreshTokens.revoke(stored.userId(), stored.tokenHash());
        if (!usable) {
            throw new InvalidTokenException();
        }
        return issueTokens(stored.userId());
    }

    /** Signs out a client. Does nothing if the token is unknown or belongs to another user. */
    public void revoke(String refreshToken, UUID expectedUserId) {
        refreshTokens.revoke(expectedUserId, hash(refreshToken));
    }

    private String newRefreshToken() {
        byte[] bytes = new byte[REFRESH_TOKEN_BYTES];
        random.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    private static String hash(String token) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(token.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("Every Java platform has SHA-256", e);
        }
    }
}
