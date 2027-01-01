package com.metanoia.sptm.persistence;

/** A record that does not fit the synchronized schema. Messages never contain values of the record. */
public class InvalidRecordException extends RuntimeException {

    public InvalidRecordException(String message) {
        super(message);
    }
}
