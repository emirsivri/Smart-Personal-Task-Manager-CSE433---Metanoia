package com.metanoia.sptm.security;

import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/** Placeholder for the key management service of the production environment. It keeps the development key out of it. */
@Component
@Profile("prod")
public class CloudKmsKeyProvider implements KeyProvider {

    @Override
    public byte[] wrapDataKey(byte[] plaintextKey) {
        throw notImplemented();
    }

    @Override
    public byte[] unwrapDataKey(byte[] wrappedKey) {
        throw notImplemented();
    }

    private static UnsupportedOperationException notImplemented() {
        return new UnsupportedOperationException("No cloud key management service is connected yet");
    }
}
