package com.metanoia.sptm.identity;

import com.metanoia.sptm.config.SptmProperties;
import java.time.Duration;
import java.util.Set;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.security.oauth2.jwt.BadJwtException;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtException;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;
import org.springframework.web.client.RestTemplate;

/** Verifies Google ID tokens by the rules of OpenID Connect. */
@Component
public class OidcGoogleIdentityVerifier implements GoogleIdentityVerifier {

    private static final String KEYS_URL = "https://www.googleapis.com/oauth2/v3/certs";
    private static final Set<String> ISSUERS = Set.of("https://accounts.google.com", "accounts.google.com");
    private static final Duration TIMEOUT = Duration.ofSeconds(5);

    private final String clientId;
    private final JwtDecoder decoder;

    @Autowired
    public OidcGoogleIdentityVerifier(SptmProperties properties) {
        this(properties.google().clientId(), googleDecoder());
    }

    /** @param decoder checks the signature and the expiry */
    OidcGoogleIdentityVerifier(String clientId, JwtDecoder decoder) {
        this.clientId = clientId;
        this.decoder = decoder;
    }

    /** Loads the keys when the first token arrives, and caches them. */
    private static JwtDecoder googleDecoder() {
        SimpleClientHttpRequestFactory requests = new SimpleClientHttpRequestFactory();
        requests.setConnectTimeout(TIMEOUT);
        requests.setReadTimeout(TIMEOUT);
        return NimbusJwtDecoder.withJwkSetUri(KEYS_URL).restOperations(new RestTemplate(requests)).build();
    }

    @Override
    public VerifiedGoogleIdentity verify(String idToken) {
        if (!StringUtils.hasText(clientId)) {
            throw new GoogleSignInNotConfiguredException();
        }
        Jwt token = decode(idToken);
        String email = token.getClaimAsString("email");
        boolean valid = ISSUERS.contains(String.valueOf(token.getClaimAsString("iss")))
                && token.getAudience() != null
                && token.getAudience().contains(clientId)
                // The decoder accepts tokens that never expire.
                && token.getExpiresAt() != null
                && StringUtils.hasText(token.getSubject())
                && StringUtils.hasText(email)
                && "true".equals(token.getClaimAsString("email_verified"));
        if (!valid) {
            throw new InvalidTokenException();
        }
        String name = token.getClaimAsString("name");
        return new VerifiedGoogleIdentity(token.getSubject(), email, StringUtils.hasText(name) ? name : email);
    }

    private Jwt decode(String idToken) {
        try {
            return decoder.decode(idToken);
        } catch (BadJwtException e) {
            throw new InvalidTokenException();
        } catch (JwtException e) {
            throw new GoogleUnavailableException();
        }
    }
}
