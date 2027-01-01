package com.metanoia.sptm.sync;

import com.metanoia.sptm.persistence.SyncRecord;
import java.time.Instant;
import java.util.Map;

/**
 * A record as clients receive it.
 *
 * @param payload the complete row, keyed by SQL column name
 */
public record ServerRecord(
        String tableName,
        String recordId,
        long version,
        boolean deleted,
        Instant updatedAt,
        Map<String, Object> payload) {

    static ServerRecord of(SyncRecord record) {
        return new ServerRecord(
                record.tableName(),
                record.recordId(),
                record.version(),
                record.deleted(),
                record.updatedAt(),
                record.payload());
    }

    /** Leaves out the payload, since it contains personal texts that must not be logged. */
    @Override
    public String toString() {
        return "ServerRecord[" + tableName + "/" + recordId + ", version=" + version + "]";
    }
}
