package com.metanoia.sptm.persistence;

import java.time.Instant;
import java.util.Map;

/**
 * One row of a synchronized table in plaintext.
 *
 * @param recordId the id of the row, or {@code taskId:contextId} for {@code task_context}
 * @param version the server version at which the row last changed
 * @param deleted whether the row is a tombstone
 * @param payload the columns by SQL name, in the JSON types that the clients use: UUIDs, dates and UTC timestamps are
 *     ISO-8601 strings
 */
public record SyncRecord(
        String tableName,
        String recordId,
        long version,
        boolean deleted,
        Instant updatedAt,
        Map<String, Object> payload) {

    /** Leaves out the payload, since it contains personal texts that must not be logged. */
    @Override
    public String toString() {
        return "SyncRecord[" + tableName + "/" + recordId + ", version=" + version + ", deleted=" + deleted + "]";
    }
}
