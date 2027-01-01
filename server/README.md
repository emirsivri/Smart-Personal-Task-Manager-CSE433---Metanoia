# SPTM Sync Server (Spring Boot)

Stateless REST synchronization and identity server (Java 21, Spring Boot, PostgreSQL 16) implementing the four server subsystems defined in `../docs/spec/architecture.md`.

## Planned Package Structure (`com.metanoia.sptm`)

```text
src/main/java/com/metanoia/sptm/
├── SptmSyncServerApplication.java
├── config/                      # SptmProperties: the sptm.* settings
├── api/                         # ServerAPI: AuthController, SyncController, DTOs, exception handlers
├── identity/                    # IdentityService: AccountService, TokenService, GoogleIdentityVerifier
├── sync/                        # SyncService: ChangeSetProcessor, PushResult, ChangeSet
├── persistence/                 # ServerPersistence: PostgresRecordStore, account, token and change stores
└── security/                    # Spring Security JWT filter, Argon2id encoder, AES-256-GCM envelope crypto (KeyProvider)
src/main/resources/
├── application.yml
└── db/migration/                # Flyway SQL migrations matching docs/spec/database-schema.md
```

## Local Database
Start PostgreSQL 16 from the repository root:
```bash
docker compose up -d
```

Any other local PostgreSQL works too, if it has the database and login from `.env.example`. With PostgreSQL 18, Flyway logs an "upgrade recommended" warning, because its version has only been tested up to PostgreSQL 17.

## Tests
```bash
mvn test
```

The `*IntegrationTest` classes need the local database. They apply the migrations to it and leave no rows behind. All other tests run without PostgreSQL.

## Sign-in
`/auth/*` is described in `../docs/spec/api-and-sync.md`. Errors have the form `{ "error": "ACCOUNT_LOCKED", "message": "..." }`.

`SPTM_JWT_SECRET` must be at least 32 bytes long. Without `SPTM_GOOGLE_CLIENT_ID`, `/auth/google` answers with 503.

## Encryption Keys
`DevLocalKeyProvider` wraps the data keys of the users with `SPTM_MASTER_KEY_BASE64`. If that key changes, existing accounts can no longer be decrypted. The `prod` profile uses `CloudKmsKeyProvider` instead, which is only a placeholder so far.
