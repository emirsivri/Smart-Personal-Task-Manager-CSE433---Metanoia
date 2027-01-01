package com.metanoia.sptm.sync;

import java.util.List;

/**
 * The outcome of a pull.
 *
 * @param serverVersion where the next pull continues
 * @param fullResyncRequired whether {@code changes} are all existing records, so that the client must remove any others
 */
public record ChangeSet(long serverVersion, boolean fullResyncRequired, List<ServerRecord> changes) {
}
