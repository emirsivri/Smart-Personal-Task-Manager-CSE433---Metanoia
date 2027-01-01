package com.metanoia.sptm.sync;

/** A push or pull that no client should send. The message contains no values of records. */
public class InvalidSyncRequestException extends RuntimeException {

    public InvalidSyncRequestException(String message) {
        super(message);
    }
}
