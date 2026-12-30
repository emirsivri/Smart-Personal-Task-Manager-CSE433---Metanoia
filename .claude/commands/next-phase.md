Pick up the next unchecked task in `docs/roadmap.md` and implement it cleanly.

Steps:
1. Read `docs/roadmap.md` and identify the first unchecked (`- [ ]`) task (or the specific task ID provided in `$ARGUMENTS`).
2. Read the relevant sections of `docs/spec/architecture.md`, `docs/spec/domain-and-rules.md`, `docs/spec/database-schema.md`, `docs/spec/api-and-sync.md`, and `docs/spec/ui-screens.md`.
3. Present a short implementation plan (files to create/edit, invariants to enforce, tests to add) before writing code.
4. Implement the task while strictly following `CLAUDE.md` architectural boundaries.
5. Write and run unit/integration tests covering both happy paths and RAD alternative/error flows.
6. Run static analysis (`flutter analyze` and/or `mvn test`).
7. Mark the completed task `- [x]` in `docs/roadmap.md` only after all checks pass, and summarize what changed.
