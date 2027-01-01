package com.metanoia.sptm.security;

/**
 * Protects the data keys of the users with a master key that the rest of the server never sees.
 *
 * <p>{@link #unwrapDataKey} is called for every encrypted value, so implementations that use a remote service should
 * cache its results for a short time.
 */
public interface KeyProvider {

    byte[] wrapDataKey(byte[] plaintextKey);

    /** @throws EncryptionException if this provider did not wrap the key */
    byte[] unwrapDataKey(byte[] wrappedKey);
}
