package com.metanoia.sptm.persistence;

import static com.metanoia.sptm.persistence.ColumnType.BOOLEAN;
import static com.metanoia.sptm.persistence.ColumnType.DATE;
import static com.metanoia.sptm.persistence.ColumnType.ENCRYPTED_TEXT;
import static com.metanoia.sptm.persistence.ColumnType.INTEGER;
import static com.metanoia.sptm.persistence.ColumnType.TEXT;
import static com.metanoia.sptm.persistence.ColumnType.TIMESTAMP;
import static com.metanoia.sptm.persistence.ColumnType.UUID_KEY;

import java.util.Arrays;
import java.util.List;
import java.util.Locale;

/**
 * The synchronized tables, each after the tables that it refers to. Nothing else can be pushed or pulled.
 *
 * <p>Only the columns that differ between the tables are listed. All have the sync columns {@code updated_at},
 * {@code version} and {@code deleted}, and all but {@code user_account} have an {@code owner_id}.
 */
enum SyncTable {
    /** The server-only columns are missing here on purpose. */
    USER_ACCOUNT(
            required("name", TEXT),
            readOnly("email", TEXT),
            readOnly("auth_provider", TEXT),
            required("weekly_review_day", TEXT),
            required("weekly_review_time", TEXT),
            required("review_reminder_enabled", BOOLEAN),
            nullable("last_review_at", TIMESTAMP)),
    MISSION_STATEMENT(
            required("current_version", INTEGER),
            required("last_updated", TIMESTAMP)),
    MISSION_STATEMENT_VERSION(
            required("mission_statement_id", UUID_KEY),
            required("version_no", INTEGER),
            required("text", ENCRYPTED_TEXT),
            required("created_at", TIMESTAMP)),
    FOCUS_AREA(
            required("mission_statement_id", UUID_KEY),
            required("name", ENCRYPTED_TEXT),
            required("description", ENCRYPTED_TEXT)),
    TASK(
            required("title", ENCRYPTED_TEXT),
            required("description", ENCRYPTED_TEXT),
            nullable("due_date", TIMESTAMP),
            nullable("location", ENCRYPTED_TEXT),
            required("priority", TEXT),
            required("status", TEXT),
            nullable("quadrant", TEXT),
            required("next_action", BOOLEAN),
            required("archived", BOOLEAN),
            nullable("mission_statement_id", UUID_KEY),
            nullable("focus_area_id", UUID_KEY),
            nullable("source_appointment_ref", TEXT)),
    SUBTASK(
            required("task_id", UUID_KEY),
            required("title", ENCRYPTED_TEXT),
            required("status", TEXT),
            required("position", INTEGER)),
    CHECKLIST_ITEM(
            required("task_id", UUID_KEY),
            required("text", ENCRYPTED_TEXT),
            required("done", BOOLEAN),
            required("position", INTEGER)),
    CONTEXT(
            required("name", ENCRYPTED_TEXT)),
    TASK_CONTEXT(List.of("task_id", "context_id")),
    INBOX_ITEM(
            required("text", ENCRYPTED_TEXT),
            required("captured_on", TIMESTAMP),
            required("processed", BOOLEAN)),
    DEADLINE_REPRESENTATION(
            required("task_id", UUID_KEY),
            required("due_date_time", TIMESTAMP),
            required("external_id", TEXT),
            required("last_synchronized", TIMESTAMP)),
    TIME_SPENT_ENTRY(
            required("task_id", UUID_KEY),
            required("date", DATE),
            required("duration_minutes", INTEGER));

    /** @param writable whether clients may change the column by synchronizing */
    record Column(String name, ColumnType type, boolean isNullable, boolean writable) {
    }

    private final List<String> keyColumns;
    private final List<Column> columns;

    SyncTable(Column... columns) {
        this(List.of("id"), columns);
    }

    SyncTable(List<String> keyColumns, Column... columns) {
        this.keyColumns = keyColumns;
        this.columns = List.of(columns);
    }

    /** @throws InvalidRecordException if the table is not synchronized */
    static SyncTable of(String tableName) {
        return Arrays.stream(values())
                .filter(table -> table.tableName().equals(tableName))
                .findFirst()
                .orElseThrow(() -> new InvalidRecordException("This table is not synchronized"));
    }

    String tableName() {
        return name().toLowerCase(Locale.ROOT);
    }

    /** The primary key. Its values, joined by colons, are the record id. */
    List<String> keyColumns() {
        return keyColumns;
    }

    String ownerColumn() {
        return this == USER_ACCOUNT ? "id" : "owner_id";
    }

    /** Whether the record id is the id of the owner, so that there is at most one record per user. */
    boolean isKeyedByOwner() {
        return this == USER_ACCOUNT || this == MISSION_STATEMENT;
    }

    List<Column> columns() {
        return columns;
    }

    private static Column required(String name, ColumnType type) {
        return new Column(name, type, false, true);
    }

    private static Column nullable(String name, ColumnType type) {
        return new Column(name, type, true, true);
    }

    private static Column readOnly(String name, ColumnType type) {
        return new Column(name, type, false, false);
    }
}
