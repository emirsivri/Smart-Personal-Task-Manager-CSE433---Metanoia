package com.metanoia.sptm.sync;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

/**
 * One entry of the outbox of a client.
 *
 * @param changeId identifies the change when it is pushed again
 * @param recordId the id of the row, or {@code taskId:contextId} for {@code task_context}
 * @param baseVersion the server version of the row that the client changed, or 0 if it did not know one
 * @param payload the complete row, keyed by SQL column name
 */
public record IncomingChange(
        UUID changeId,
        String tableName,
        String recordId,
        Operation operation,
        long baseVersion,
        Instant updatedAt,
        Map<String, Object> payload) {

    public enum Operation {
        UPSERT,
        DELETE
    }

    /** Leaves out the payload, since it contains personal texts that must not be logged. */
    @Override
    public String toString() {
        return "IncomingChange[" + changeId + ", " + operation + " " + tableName + "/" + recordId + "]";
    }
}
