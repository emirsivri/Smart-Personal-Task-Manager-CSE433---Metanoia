# SPTM Sync Server (Spring Boot)

Stateless REST synchronization and identity server (Java 21, Spring Boot, PostgreSQL 16) implementing the four server subsystems defined in `../docs/spec/architecture.md`.

## Planned Package Structure (`com.metanoia.sptm`)

```text
src/main/java/com/metanoia/sptm/
├── SptmSyncServerApplication.java
├── api/                         # ServerAPI: AuthController, SyncController, DTOs, exception handlers
├── identity/                    # IdentityService: AccountService, TokenService, GoogleIdentityVerifier
├── sync/                        # SyncService: ChangeSetProcessor, PushResult, ChangeSet
├── persistence/                 # ServerPersistence: PostgresRecordStore, Flyway migrations, entities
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
