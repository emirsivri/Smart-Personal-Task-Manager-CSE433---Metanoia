package com.metanoia.sptm.security;

import com.metanoia.sptm.config.SptmProperties;
import java.nio.charset.StandardCharsets;
import java.util.Base64;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/** Keeps the master key in the configuration. For development and tests only. */
@Component
@Profile("!prod")
public class DevLocalKeyProvider implements KeyProvider {

    private static final byte[] AAD = "sptm:data-key".getBytes(StandardCharsets.UTF_8);

    private final AesGcm aesGcm = new AesGcm();
    private final byte[] masterKey;

    /** @throws IllegalArgumentException if the master key is not Base64 of 32 bytes */
    public DevLocalKeyProvider(SptmProperties properties) {
        masterKey = decode(properties.encryption().masterKeyBase64());
    }

    @Override
    public byte[] wrapDataKey(byte[] plaintextKey) {
        return aesGcm.encrypt(masterKey, plaintextKey, AAD);
    }

    @Override
    public byte[] unwrapDataKey(byte[] wrappedKey) {
        return aesGcm.decrypt(masterKey, wrappedKey, AAD);
    }

    /** The messages do not repeat the invalid key, since it may be a mistyped secret. */
    private static byte[] decode(String base64) {
        byte[] key;
        try {
            key = Base64.getDecoder().decode(base64 == null ? "" : base64.strip());
        } catch (IllegalArgumentException e) {
            throw new IllegalArgumentException("sptm.encryption.master-key-base64 is not valid Base64");
        }
        if (key.length != AesGcm.KEY_BYTES) {
            throw new IllegalArgumentException(
                    "sptm.encryption.master-key-base64 must encode 32 bytes, but encodes " + key.length);
        }
        return key;
    }
}
