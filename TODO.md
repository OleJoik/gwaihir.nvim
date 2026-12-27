# Gwaihir TODO

Migrate the existing agent incrementally. Keep each change small, tested, and
independent from the original implementation.

## Access control

- [ ] Create independent access instances with injected root and policy path.
- [ ] Default to denying every operation.
- [ ] Validate project-relative paths and traversal attempts.
- [ ] Add in-memory file and directory targets.
- [ ] Keep read, edit, create, move, and delete grants independent.
- [ ] Validate complete policies without replacing valid active state.
- [ ] Add isolated, atomic policy persistence with restrictive permissions.

## Later migration order

1. Read-only path resolution, file listing, and file reading.
2. Grep collection with disclosure review kept separate from search.
3. File mutation primitives, followed by approval UI.
4. HTTP, credentials, OAuth callback, and authentication.
5. Model streaming, tool orchestration, and loop diagnostics.
6. Session persistence and restoration.
7. Chat, history, access, and review UI.
