package com.metanoia.sptm.security;

import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.Base64;
import org.springframework.stereotype.Service;

/**
 * Encrypts the personal texts of a user with AES-256-GCM and the data key of that user (SDD 3.5.2).
 *
 * <p>Data keys are only passed around in wrapped form. The {@code aad} names the place that a value belongs to. It is
 * not secret, but decryption fails if the value is found in another place.
 */
@Service
public class EnvelopeEncryptionService {

    private final AesGcm aesGcm = new AesGcm();
    private final KeyProvider keyProvider;

    public EnvelopeEncryptionService(KeyProvider keyProvider) {
        this.keyProvider = keyProvider;
    }

    /** Creates the data key of a new user. */
    public byte[] generateWrappedDataKey() {
        byte[] dataKey = aesGcm.newKey();
        try {
            return keyProvider.wrapDataKey(dataKey);
        } finally {
            Arrays.fill(dataKey, (byte) 0);
        }
    }

    /** Returns Base64 text that is different every time. */
    public String encryptText(String plaintext, byte[] wrappedDataKey, String aad) {
        byte[] dataKey = keyProvider.unwrapDataKey(wrappedDataKey);
        try {
            return Base64.getEncoder().encodeToString(
                    aesGcm.encrypt(dataKey, utf8(plaintext), utf8(aad)));
        } finally {
            Arrays.fill(dataKey, (byte) 0);
        }
    }

    /** @throws EncryptionException if the ciphertext was modified, or the key or {@code aad} is a different one */
    public String decryptText(String ciphertext, byte[] wrappedDataKey, String aad) {
        byte[] encrypted;
        try {
            encrypted = Base64.getDecoder().decode(ciphertext);
        } catch (IllegalArgumentException e) {
            throw new EncryptionException("The encrypted data is not valid Base64");
        }
        byte[] dataKey = keyProvider.unwrapDataKey(wrappedDataKey);
        try {
            return new String(aesGcm.decrypt(dataKey, encrypted, utf8(aad)), StandardCharsets.UTF_8);
        } finally {
            Arrays.fill(dataKey, (byte) 0);
        }
    }

    /** Like {@link #encryptText}, but keeps null, so that it is stored as SQL {@code NULL}. */
    public String encryptNullable(String plaintext, byte[] wrappedDataKey, String aad) {
        return plaintext == null ? null : encryptText(plaintext, wrappedDataKey, aad);
    }

    public String decryptNullable(String ciphertext, byte[] wrappedDataKey, String aad) {
        return ciphertext == null ? null : decryptText(ciphertext, wrappedDataKey, aad);
    }

    private static byte[] utf8(String text) {
        return text.getBytes(StandardCharsets.UTF_8);
    }
}
