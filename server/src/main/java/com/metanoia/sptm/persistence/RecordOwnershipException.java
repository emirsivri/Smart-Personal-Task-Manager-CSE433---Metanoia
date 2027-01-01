package com.metanoia.sptm.persistence;

/** An attempt to write a record that belongs to another user. */
public class RecordOwnershipException extends RuntimeException {

    public RecordOwnershipException(String tableName) {
        super("The " + tableName + " record belongs to another user");
    }
}
