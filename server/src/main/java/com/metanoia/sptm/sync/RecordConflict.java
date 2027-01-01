package com.metanoia.sptm.sync;

import java.util.UUID;

/**
 * A change that was not applied, because the record has changed since the client last saw it.
 *
 * @param serverRecord the current record, which the client compares with its own
 */
public record RecordConflict(UUID changeId, String tableName, String recordId, ServerRecord serverRecord) {
}
