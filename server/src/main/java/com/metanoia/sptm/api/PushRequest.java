package com.metanoia.sptm.api;

import com.metanoia.sptm.sync.IncomingChange;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

record PushRequest(
        @NotNull(message = "changes is missing") List<@NotNull(message = "A change is null") @Valid Change> changes) {

    record Change(
            @NotNull(message = "changeId is missing") UUID changeId,
            @NotBlank(message = "tableName is missing") String tableName,
            @NotBlank(message = "recordId is missing") String recordId,
            @NotNull(message = "operation is missing") IncomingChange.Operation operation,
            @NotNull(message = "baseVersion is missing") @PositiveOrZero(message = "baseVersion is negative")
                    Long baseVersion,
            @NotNull(message = "updatedAt is missing") Instant updatedAt,
            @NotNull(message = "payload is missing") Map<String, Object> payload) {

        IncomingChange toIncomingChange() {
            return new IncomingChange(changeId, tableName, recordId, operation, baseVersion, updatedAt, payload);
        }

        /** Spring logs request bodies at debug level, so this leaves out the personal texts. */
        @Override
        public String toString() {
            return "Change[" + changeId + "]";
        }
    }

    List<IncomingChange> toIncomingChanges() {
        return changes.stream().map(Change::toIncomingChange).toList();
    }
}
