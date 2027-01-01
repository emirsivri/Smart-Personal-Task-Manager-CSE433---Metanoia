package com.metanoia.sptm.security;

/**
 * Data could not be decrypted: it was modified, or the key or context is not the one it was encrypted with. Messages
 * never contain keys or plaintext.
 */
public class EncryptionException extends RuntimeException {

    public EncryptionException(String message) {
        super(message);
    }

    public EncryptionException(String message, Throwable cause) {
        super(message, cause);
    }
}
