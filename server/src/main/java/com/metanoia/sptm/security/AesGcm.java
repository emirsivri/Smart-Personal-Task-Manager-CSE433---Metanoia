package com.metanoia.sptm.security;

import java.nio.ByteBuffer;
import java.security.GeneralSecurityException;
import java.security.SecureRandom;
import javax.crypto.Cipher;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;

/** AES-256-GCM with a random IV per message. The output is the IV, the ciphertext and the authentication tag. */
final class AesGcm {

    static final int KEY_BYTES = 32;
    private static final int IV_BYTES = 12;
    private static final int TAG_BYTES = 16;
    private static final String TRANSFORMATION = "AES/GCM/NoPadding";

    private final SecureRandom random = new SecureRandom();

    byte[] newKey() {
        return randomBytes(KEY_BYTES);
    }

    byte[] encrypt(byte[] key, byte[] plaintext, byte[] aad) {
        byte[] iv = randomBytes(IV_BYTES);
        try {
            byte[] ciphertext = cipher(Cipher.ENCRYPT_MODE, key, iv, aad).doFinal(plaintext);
            return ByteBuffer.allocate(iv.length + ciphertext.length).put(iv).put(ciphertext).array();
        } catch (GeneralSecurityException e) {
            throw new EncryptionException("Encryption failed", e);
        }
    }

    byte[] decrypt(byte[] key, byte[] encrypted, byte[] aad) {
        if (encrypted.length < IV_BYTES + TAG_BYTES) {
            throw new EncryptionException("The encrypted data is incomplete");
        }
        byte[] iv = new byte[IV_BYTES];
        byte[] ciphertext = new byte[encrypted.length - IV_BYTES];
        ByteBuffer.wrap(encrypted).get(iv).get(ciphertext);
        try {
            return cipher(Cipher.DECRYPT_MODE, key, iv, aad).doFinal(ciphertext);
        } catch (GeneralSecurityException e) {
            throw new EncryptionException("The encrypted data, its key or its context is not authentic", e);
        }
    }

    private static Cipher cipher(int mode, byte[] key, byte[] iv, byte[] aad) throws GeneralSecurityException {
        Cipher cipher = Cipher.getInstance(TRANSFORMATION);
        cipher.init(mode, new SecretKeySpec(key, "AES"), new GCMParameterSpec(TAG_BYTES * Byte.SIZE, iv));
        cipher.updateAAD(aad);
        return cipher;
    }

    private byte[] randomBytes(int length) {
        byte[] bytes = new byte[length];
        random.nextBytes(bytes);
        return bytes;
    }
}
