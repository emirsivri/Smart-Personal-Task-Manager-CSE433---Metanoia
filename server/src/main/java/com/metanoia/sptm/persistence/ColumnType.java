package com.metanoia.sptm.persistence;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.DateTimeException;
import java.time.Instant;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.time.format.DateTimeFormatter;
import java.util.UUID;

/** Converts between the JSON values of a payload and the values of a column. Neither side is null. */
enum ColumnType {
    TEXT {
        @Override
        Object toSql(Object json) {
            return (String) json;
        }

        @Override
        Object read(ResultSet row, String column) throws SQLException {
            return row.getString(column);
        }
    },

    /** Converted like {@link #TEXT}. {@code PostgresRecordStore} encrypts and decrypts it. */
    ENCRYPTED_TEXT {
        @Override
        Object toSql(Object json) {
            return TEXT.toSql(json);
        }

        @Override
        Object read(ResultSet row, String column) throws SQLException {
            return TEXT.read(row, column);
        }
    },

    UUID_KEY {
        @Override
        Object toSql(Object json) {
            return UUID.fromString((String) json);
        }

        @Override
        Object read(ResultSet row, String column) throws SQLException {
            return row.getString(column);
        }
    },

    INTEGER {
        @Override
        Object toSql(Object json) {
            return switch (json) {
                case Integer value -> value;
                case Long value -> Math.toIntExact(value);
                default -> throw new IllegalArgumentException("Not an integer");
            };
        }

        @Override
        Object read(ResultSet row, String column) throws SQLException {
            return row.getObject(column, Integer.class);
        }
    },

    BOOLEAN {
        @Override
        Object toSql(Object json) {
            return (Boolean) json;
        }

        @Override
        Object read(ResultSet row, String column) throws SQLException {
            return row.getObject(column, Boolean.class);
        }
    },

    TIMESTAMP {
        @Override
        Object toSql(Object json) {
            return OffsetDateTime.parse((String) json).withOffsetSameInstant(ZoneOffset.UTC);
        }

        @Override
        Object read(ResultSet row, String column) throws SQLException {
            OffsetDateTime value = row.getObject(column, OffsetDateTime.class);
            return value == null ? null : formatTimestamp(value.toInstant());
        }
    },

    DATE {
        @Override
        Object toSql(Object json) {
            return LocalDate.parse((String) json);
        }

        @Override
        Object read(ResultSet row, String column) throws SQLException {
            LocalDate value = row.getObject(column, LocalDate.class);
            return value == null ? null : value.toString();
        }
    };

    /** The fixed millisecond precision of the clients. */
    private static final DateTimeFormatter TIMESTAMP_FORMAT =
            DateTimeFormatter.ofPattern("uuuu-MM-dd'T'HH:mm:ss.SSS'Z'").withZone(ZoneOffset.UTC);

    static String formatTimestamp(Instant instant) {
        return TIMESTAMP_FORMAT.format(instant);
    }

    abstract Object toSql(Object json);

    /** Returns null for SQL {@code NULL}. */
    abstract Object read(ResultSet row, String column) throws SQLException;

    /** @throws InvalidRecordException if the value has the wrong type or format */
    Object parse(Object json, String column) {
        try {
            return toSql(json);
        } catch (ClassCastException | IllegalArgumentException | ArithmeticException | DateTimeException e) {
            throw new InvalidRecordException("The value of " + column + " is not valid");
        }
    }
}
