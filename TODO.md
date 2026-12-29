# Gwaihir TODO

Migrate the existing agent incrementally. Keep each change small, tested, and
independent from the original implementation.

## Next: an end-to-end file read

- [ ] Wire the real read-file tool entry point through a shared filesystem
  boundary that enforces project containment and read grants.
- [ ] In headless tests with a temporary project, verify that an ungranted read
  returns no contents and an exact-file grant allows that file, not its neighbor.
- [ ] Verify that a granted path resolving outside the project returns no
  contents. Then try the read tool in Neovim.
- [ ] Follow with one mutation: create an empty file through the same boundary.
  Verify that a destination-parent grant allows it and a denial leaves the
  filesystem unchanged.

Keep the existing policy tests. Pull access backlog items into a working slice
as needed; don't wait to finish the backlog or add model, chat, or persistence
integration before testing the read path.

## Access control backlog

- [x] Define the operation enum, `check`, `permissions`, and explicit file and directory grant/revoke methods.
- [x] Default new access instances to denying every operation.
- [x] Test exact file grants, recursive directory grants, and exact revocation.
- [x] Test that access instances keep roots and grants independent.
- [x] Reject unsupported operations consistently from every method.
- [x] Reject non-string paths in file and directory grant/revoke methods.
- [x] Reject empty, absolute, traversal, repeated-separator, trailing-separator, and NUL paths.
- [x] Require portable `/` policy paths; reject backslashes, drive paths, and UNC paths.
- [x] Support `grant_directory(operation, ".")` as a project-wide grant.
- [ ] Support `check(operation, ".")` for checking access at the project root.
- [x] Test directory path-segment boundaries such as `folder` versus `folder-other`.
- [ ] Make `create` grants directory-only. A grant authorizes adding files and
  directories under that directory, not editing or overwriting existing
  entries. Reject exact-file `create` grants.
- [ ] Check `create` permission on the destination's immediate parent, using
  `.` for top-level destinations and honoring recursive directory grants. Keep
  policy checks independent of the filesystem.
- [ ] Update the independence tests for valid grant scopes: cover file
  read/edit/move/delete and directory read/edit/create/move/delete, including
  revocation. Test exact-file `create` rejection and parent checks for nested
  and top-level destinations.
- [ ] With the file mutation tools, require destination-parent `create`
  permission for creating files or directories, copying files, and moving or
  renaming files. Also require source `read` for copy and source `move` for
  move; neither replaces the destination check.
- [ ] Add explicit directory creation. Require an existing parent and an
  unused destination; do not implicitly create missing parents or overwrite
  existing entries.
- [ ] Test that mutations honor those checks: file and directory creation use
  the same permission, copy and move are denied if either required permission
  is missing, and same-directory renames still require destination-parent
  `create`.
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

1. File listing through the shared filesystem boundary.
2. Grep collection with disclosure review kept separate from search.
3. Remaining file mutation primitives, followed by approval UI.
4. HTTP, credentials, OAuth callback, and authentication.
5. Model streaming, tool orchestration, and loop diagnostics.
6. Session persistence and restoration.
7. Chat, history, access, and review UI.
