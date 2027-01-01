package com.metanoia.sptm.sync;

/** A change of a record that belongs to another user. */
public class RecordAccessDeniedException extends RuntimeException {

    public RecordAccessDeniedException() {
        super("This record cannot be changed");
    }
}
