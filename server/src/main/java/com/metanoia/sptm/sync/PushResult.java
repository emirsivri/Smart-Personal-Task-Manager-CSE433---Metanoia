package com.metanoia.sptm.sync;

import java.util.List;
import java.util.UUID;

/**
 * The outcome of a push.
 *
 * @param acceptedIds the changes that the client can remove from its outbox
 */
public record PushResult(List<UUID> acceptedIds, long serverVersion, List<RecordConflict> conflicts) {
}
