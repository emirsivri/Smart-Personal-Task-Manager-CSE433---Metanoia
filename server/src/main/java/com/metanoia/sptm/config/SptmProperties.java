package com.metanoia.sptm.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

/** The {@code sptm.*} settings. The string representations leave out the secrets. */
@ConfigurationProperties("sptm")
public record SptmProperties(Jwt jwt, Encryption encryption, Google google) {

    public record Jwt(String secret, int accessTtlMinutes, int refreshTtlDays) {

        @Override
        public String toString() {
            return "Jwt[accessTtlMinutes=" + accessTtlMinutes + ", refreshTtlDays=" + refreshTtlDays + "]";
        }
    }

    /** @param masterKeyBase64 the 256-bit key of {@code DevLocalKeyProvider} */
    public record Encryption(String masterKeyBase64) {

        @Override
        public String toString() {
            return "Encryption[]";
        }
    }

    /** @param clientId blank if Google sign-in is disabled */
    public record Google(String clientId) {
    }
}
