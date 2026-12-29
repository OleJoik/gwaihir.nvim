# Gwaihir TODO

Migrate the existing agent incrementally. Keep each change small, tested, and
independent from the original implementation.

## Access control

- [x] Define the operation enum, `check`, `permissions`, and explicit file and directory grant/revoke methods.
- [x] Default new access instances to denying every operation.
- [x] Test exact file grants, recursive directory grants, and exact revocation.
- [x] Test that access instances keep roots and grants independent.
- [x] Reject unsupported operations consistently from every method.
- [x] Reject non-string paths in file and directory grant/revoke methods.
- [x] Reject empty, absolute, traversal, repeated-separator, trailing-separator, and NUL paths.
- [ ] Require portable `/` policy paths; reject backslashes, drive paths, and UNC paths.
- [ ] Support `grant_directory(operation, ".")` as a project-wide grant.
- [ ] Test directory path-segment boundaries such as `folder` versus `folder-other`.
- [ ] Test that read, edit, create, move, and delete grants remain independent.
- [ ] Test defensive copies on `permissions()` results.
- [ ] Make duplicate grants and missing revocations explicitly idempotent.
- [ ] Test exact revocation when an ancestor grant still permits the path.
- [ ] Validate the configured project root without making policy checks inspect the filesystem.
- [ ] Validate permissions loaded at construction without exposing partially valid state.
- [ ] Add isolated, atomic policy persistence with restrictive permissions.
- [ ] Resolve native roots, symlinks, junctions, case, and containment in the filesystem layer.
- [ ] Compose safe existing-file enumeration with read grants for the list-files tool.
- [ ] Present and edit permissions in a reusable dedicated access tab.

## Later migration order

1. Read-only path resolution, file listing, and file reading.
2. Grep collection with disclosure review kept separate from search.
3. File mutation primitives, followed by approval UI.
4. HTTP, credentials, OAuth callback, and authentication.
5. Model streaming, tool orchestration, and loop diagnostics.
6. Session persistence and restoration.
7. Chat, history, access, and review UI.
