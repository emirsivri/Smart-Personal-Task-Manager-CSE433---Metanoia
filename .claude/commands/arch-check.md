Perform a strict architecture and SDD compliance audit of the SPTM codebase.

1. Read `docs/spec/architecture.md` and `docs/spec/domain-and-rules.md`.
2. Inspect imports across `client/lib/` (if present) and verify:
   - `presentation/` ONLY imports Application facades/DTOs/enums — never `infrastructure/`, SQL, repositories, or `ApiClient`.
   - `application/` NEVER writes SQL and follows the exact acyclic dependency DAG (`TaskManagement` does NOT depend on `Prioritization`, `GTDWorkflow`, `CalendarIntegration`, `ProgressTracking`, or `WeeklyReview`; ONLY `AccountManagement` calls `CloudSync`).
   - All OS/platform plugin calls are isolated inside `infrastructure/platform_services/`.
   - Required patterns are present: Facade, Repository, Observer (`TaskChangedListener`), Adapter (`CalendarAdapter`), Strategy (`CoveyClassifier`).
3. Inspect `server/src/` (if present) and verify:
   - Every query/write in `ServerPersistence` scopes by `owner_id` derived solely from the authenticated JWT principal.
   - `Appointment` content is NOT stored on the server.
   - Sensitive text columns listed in `docs/spec/database-schema.md` are encrypted before persistence.
4. Run `flutter analyze` / `flutter test` (if `client/pubspec.yaml` exists) and `mvn test` (if `server/pom.xml` exists).
5. Report any violations with exact file paths and line numbers, or confirm compliance.
