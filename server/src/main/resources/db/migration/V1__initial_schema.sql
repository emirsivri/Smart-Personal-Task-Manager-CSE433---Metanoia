-- Initial schema of the SPTM Sync Server (docs/spec/database-schema.md).
--
-- Columns marked "encrypted" hold Base64 text produced by EnvelopeEncryptionService.
-- There is deliberately no table for appointments: they never leave the device (DG-2, DG-8).
--
-- Foreign keys between user records include owner_id, so that a record can never refer to one of
-- another user. This is what the UNIQUE (id, owner_id) constraints are for.

CREATE TABLE user_account (
    id                      UUID PRIMARY KEY,
    name                    TEXT        NOT NULL,
    email                   TEXT        NOT NULL UNIQUE CHECK (email = lower(email)),
    -- Null for accounts that only sign in with Google.
    password_hash           TEXT,
    auth_provider           TEXT        NOT NULL CHECK (auth_provider IN ('LOCAL', 'GOOGLE')),
    failed_login_attempts   INT         NOT NULL DEFAULT 0 CHECK (failed_login_attempts >= 0),
    locked_until            TIMESTAMPTZ,
    -- The AES-256 key of this user, wrapped by the KeyProvider.
    encrypted_data_key      BYTEA       NOT NULL,
    -- The last version that was given to a record of this user.
    sync_version            BIGINT      NOT NULL DEFAULT 0,
    weekly_review_day       TEXT        NOT NULL DEFAULT 'Sunday' CHECK (weekly_review_day IN
        ('Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday')),
    weekly_review_time      TEXT        NOT NULL DEFAULT '19:00'
        CHECK (weekly_review_time ~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'),
    review_reminder_enabled BOOLEAN     NOT NULL DEFAULT TRUE,
    last_review_at          TIMESTAMPTZ,
    updated_at              TIMESTAMPTZ NOT NULL,
    version                 BIGINT      NOT NULL DEFAULT 0,
    deleted                 BOOLEAN     NOT NULL DEFAULT FALSE
);

CREATE TABLE mission_statement (
    id              UUID PRIMARY KEY,
    owner_id        UUID        NOT NULL UNIQUE REFERENCES user_account (id),
    current_version INT         NOT NULL CHECK (current_version >= 1),
    last_updated    TIMESTAMPTZ NOT NULL,
    updated_at      TIMESTAMPTZ NOT NULL,
    version         BIGINT      NOT NULL DEFAULT 0,
    deleted         BOOLEAN     NOT NULL DEFAULT FALSE,
    -- At most one Mission Statement per user, even if created offline on two devices.
    CHECK (id = owner_id),
    UNIQUE (id, owner_id)
);

CREATE TABLE mission_statement_version (
    id                   UUID PRIMARY KEY,
    owner_id             UUID        NOT NULL REFERENCES user_account (id),
    mission_statement_id UUID        NOT NULL,
    version_no           INT         NOT NULL,
    text                 TEXT        NOT NULL, -- encrypted
    created_at           TIMESTAMPTZ NOT NULL,
    updated_at           TIMESTAMPTZ NOT NULL,
    version              BIGINT      NOT NULL DEFAULT 0,
    deleted              BOOLEAN     NOT NULL DEFAULT FALSE,
    UNIQUE (mission_statement_id, version_no),
    FOREIGN KEY (mission_statement_id, owner_id) REFERENCES mission_statement (id, owner_id)
);

CREATE TABLE focus_area (
    id                   UUID PRIMARY KEY,
    owner_id             UUID        NOT NULL REFERENCES user_account (id),
    mission_statement_id UUID        NOT NULL,
    name                 TEXT        NOT NULL,            -- encrypted
    description          TEXT        NOT NULL DEFAULT '', -- encrypted
    updated_at           TIMESTAMPTZ NOT NULL,
    version              BIGINT      NOT NULL DEFAULT 0,
    deleted              BOOLEAN     NOT NULL DEFAULT FALSE,
    UNIQUE (id, owner_id),
    FOREIGN KEY (mission_statement_id, owner_id) REFERENCES mission_statement (id, owner_id)
);

CREATE TABLE task (
    id                     UUID PRIMARY KEY,
    owner_id               UUID        NOT NULL REFERENCES user_account (id),
    title                  TEXT        NOT NULL CHECK (title <> ''), -- encrypted
    description            TEXT        NOT NULL DEFAULT '',          -- encrypted
    due_date               TIMESTAMPTZ,
    location               TEXT,                                     -- encrypted
    priority               TEXT        NOT NULL CHECK (priority IN ('High', 'Medium', 'Low')),
    status                 TEXT        NOT NULL
        CHECK (status IN ('NotStarted', 'InProgress', 'Completed', 'Deferred')),
    quadrant               TEXT        CHECK (quadrant IN ('Q1', 'Q2', 'Q3', 'Q4')),
    next_action            BOOLEAN     NOT NULL DEFAULT FALSE,
    archived               BOOLEAN     NOT NULL DEFAULT FALSE,
    mission_statement_id   UUID,
    focus_area_id          UUID,
    source_appointment_ref TEXT,
    updated_at             TIMESTAMPTZ NOT NULL,
    version                BIGINT      NOT NULL DEFAULT 0,
    deleted                BOOLEAN     NOT NULL DEFAULT FALSE,
    CONSTRAINT task_serves_mission_or_focus_area CHECK (
        (mission_statement_id IS NOT NULL AND focus_area_id IS NULL)
        OR (mission_statement_id IS NULL AND focus_area_id IS NOT NULL)),
    CONSTRAINT task_archived_only_if_completed CHECK (NOT archived OR status = 'Completed'),
    UNIQUE (id, owner_id),
    FOREIGN KEY (mission_statement_id, owner_id) REFERENCES mission_statement (id, owner_id),
    FOREIGN KEY (focus_area_id, owner_id) REFERENCES focus_area (id, owner_id) ON DELETE RESTRICT
);

CREATE TABLE subtask (
    id         UUID PRIMARY KEY,
    owner_id   UUID        NOT NULL REFERENCES user_account (id),
    task_id    UUID        NOT NULL,
    title      TEXT        NOT NULL, -- encrypted
    status     TEXT        NOT NULL
        CHECK (status IN ('NotStarted', 'InProgress', 'Completed', 'Deferred')),
    position   INT         NOT NULL DEFAULT 0,
    updated_at TIMESTAMPTZ NOT NULL,
    version    BIGINT      NOT NULL DEFAULT 0,
    deleted    BOOLEAN     NOT NULL DEFAULT FALSE,
    FOREIGN KEY (task_id, owner_id) REFERENCES task (id, owner_id) ON DELETE CASCADE
);

CREATE TABLE checklist_item (
    id         UUID PRIMARY KEY,
    owner_id   UUID        NOT NULL REFERENCES user_account (id),
    task_id    UUID        NOT NULL,
    text       TEXT        NOT NULL, -- encrypted
    done       BOOLEAN     NOT NULL DEFAULT FALSE,
    position   INT         NOT NULL DEFAULT 0,
    updated_at TIMESTAMPTZ NOT NULL,
    version    BIGINT      NOT NULL DEFAULT 0,
    deleted    BOOLEAN     NOT NULL DEFAULT FALSE,
    FOREIGN KEY (task_id, owner_id) REFERENCES task (id, owner_id) ON DELETE CASCADE
);

CREATE TABLE context (
    id         UUID PRIMARY KEY,
    owner_id   UUID        NOT NULL REFERENCES user_account (id),
    name       TEXT        NOT NULL, -- encrypted
    updated_at TIMESTAMPTZ NOT NULL,
    version    BIGINT      NOT NULL DEFAULT 0,
    deleted    BOOLEAN     NOT NULL DEFAULT FALSE,
    UNIQUE (id, owner_id)
);

CREATE TABLE task_context (
    task_id    UUID        NOT NULL,
    context_id UUID        NOT NULL,
    owner_id   UUID        NOT NULL REFERENCES user_account (id),
    updated_at TIMESTAMPTZ NOT NULL,
    version    BIGINT      NOT NULL DEFAULT 0,
    deleted    BOOLEAN     NOT NULL DEFAULT FALSE,
    PRIMARY KEY (task_id, context_id),
    FOREIGN KEY (task_id, owner_id) REFERENCES task (id, owner_id) ON DELETE CASCADE,
    FOREIGN KEY (context_id, owner_id) REFERENCES context (id, owner_id) ON DELETE CASCADE
);

CREATE TABLE inbox_item (
    id          UUID PRIMARY KEY,
    owner_id    UUID        NOT NULL REFERENCES user_account (id),
    text        TEXT        NOT NULL, -- encrypted
    captured_on TIMESTAMPTZ NOT NULL,
    processed   BOOLEAN     NOT NULL DEFAULT FALSE,
    updated_at  TIMESTAMPTZ NOT NULL,
    version     BIGINT      NOT NULL DEFAULT 0,
    deleted     BOOLEAN     NOT NULL DEFAULT FALSE
);

CREATE TABLE deadline_representation (
    id                UUID PRIMARY KEY,
    owner_id          UUID        NOT NULL REFERENCES user_account (id),
    task_id           UUID        NOT NULL UNIQUE,
    due_date_time     TIMESTAMPTZ NOT NULL,
    external_id       TEXT        NOT NULL,
    last_synchronized TIMESTAMPTZ NOT NULL,
    updated_at        TIMESTAMPTZ NOT NULL,
    version           BIGINT      NOT NULL DEFAULT 0,
    deleted           BOOLEAN     NOT NULL DEFAULT FALSE,
    FOREIGN KEY (task_id, owner_id) REFERENCES task (id, owner_id) ON DELETE CASCADE
);

CREATE TABLE time_spent_entry (
    id               UUID PRIMARY KEY,
    owner_id         UUID        NOT NULL REFERENCES user_account (id),
    task_id          UUID        NOT NULL,
    date             DATE        NOT NULL,
    duration_minutes INT         NOT NULL CHECK (duration_minutes > 0),
    updated_at       TIMESTAMPTZ NOT NULL,
    version          BIGINT      NOT NULL DEFAULT 0,
    deleted          BOOLEAN     NOT NULL DEFAULT FALSE,
    FOREIGN KEY (task_id, owner_id) REFERENCES task (id, owner_id) ON DELETE CASCADE
);

-- Server-only tables

CREATE TABLE refresh_token (
    id         UUID PRIMARY KEY,
    user_id    UUID        NOT NULL REFERENCES user_account (id),
    -- SHA-256. The token itself is never stored.
    token_hash TEXT        NOT NULL UNIQUE,
    expires_at TIMESTAMPTZ NOT NULL,
    revoked    BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL
);

-- Recognizes changes that are pushed again after a network failure.
CREATE TABLE processed_change (
    change_id       UUID PRIMARY KEY,
    user_id         UUID        NOT NULL REFERENCES user_account (id),
    applied_version BIGINT      NOT NULL,
    processed_at    TIMESTAMPTZ NOT NULL
);

-- Delta pulls: the records of one owner since a version. user_account is found by its primary key.
CREATE INDEX mission_statement_delta ON mission_statement (owner_id, version);
CREATE INDEX mission_statement_version_delta ON mission_statement_version (owner_id, version);
CREATE INDEX focus_area_delta ON focus_area (owner_id, version);
CREATE INDEX task_delta ON task (owner_id, version);
CREATE INDEX subtask_delta ON subtask (owner_id, version);
CREATE INDEX checklist_item_delta ON checklist_item (owner_id, version);
CREATE INDEX context_delta ON context (owner_id, version);
CREATE INDEX task_context_delta ON task_context (owner_id, version);
CREATE INDEX inbox_item_delta ON inbox_item (owner_id, version);
CREATE INDEX deadline_representation_delta ON deadline_representation (owner_id, version);
CREATE INDEX time_spent_entry_delta ON time_spent_entry (owner_id, version);

-- Foreign keys that are checked when the referenced record is purged.
CREATE INDEX task_focus_area ON task (focus_area_id);
CREATE INDEX subtask_task ON subtask (task_id);
CREATE INDEX checklist_item_task ON checklist_item (task_id);
CREATE INDEX task_context_context ON task_context (context_id);
CREATE INDEX time_spent_entry_task ON time_spent_entry (task_id);
CREATE INDEX refresh_token_user ON refresh_token (user_id);
CREATE INDEX processed_change_user ON processed_change (user_id);
