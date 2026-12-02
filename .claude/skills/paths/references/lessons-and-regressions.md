# Lessons from history and current review candidates

## Historical fixes to protect
Commit `8ea1f6507b60f7d5e0cf6f14b03c8fc518c9c3e6` (v1.5) and the original PATHS conversation establish these regression requirements. Confirm current implementation and tests before changes.
| Regression | Required invariant |
|---|---|
| /DelExt overwrote PATH with extension data | Write only PATHEXT, both overloads and scopes |
| String.Insert result discarded | Persist normalized extension with leading dot |
| Duplicate extension appended | Case/dot-insensitive duplicate detection |
| Registry reads expanded percent variables | Raw DoNotExpandEnvironmentNames for both variables |
| REG_EXPAND_SZ converted to REG_SZ | Preserve expandable type; keep REG_SZ where appropriate |
| Clean sorted lists | Stable original search precedence |
| Clean created absent values | Distinguish absent from empty and avoid creating them |
| CLI List/Del index mismatch | One-based CLI, zero-based internal |
| Negative index crashed | Explicit valid-range check and safe failure |
| Export unescaped backslash/quote | UTF-16 hex(2), terminating NUL, wrapped lines |
| Missing values exported as empty | Omit absent values |
| AddExt missing value said directory | Correct extension-specific error and example |
| Invalid semicolon/wildcard accepted | Explicit Windows validation before changing state |
| Unhandled access denied | Clear error without automatic privilege escalation |
| No environment refresh notification | Notify appropriately after successful mutation, not as routine test |

- The owner accepted PATHS v1.5 as complete before requesting a separate DevCase adaptation. Do not transfer DevCase-specific public API changes. The owner explicitly rejected unrequested new methods, P/Invoke and behavior changes in that other task; keep this repository's task scope similarly tight.
- The earlier AppVeyor artifact advice is already addressed by latest CI; current exclusions cover test bin paths. Do not duplicate or revert pipeline changes merely because old advice says they are pending.

## Static candidates (not reproduced; investigate when relevant, not automatic changes)
- HIGH, partial updates: unscoped add/delete, Clean and Restore perform sequential writes across user and machine. A later access denial can leave HKCU changed while HKLM remains untouched; the exception path bypasses ExitAfterModification and its notification. Plan/validate entire operation, track actual outcomes and avoid blanket rollback. Test fault injection without real keys.
- HIGH, validation before mutation: CLI AddDirectory/AddExtension and delete helpers create an empty value if absent BEFORE validation or existence/index checks. Invalid input or a missing target may therefore change registry state, contrary to no-op expectation. Direct PathUtil mutators can also rewrite unchanged lists or create absent values. Tests must distinguish absence, empty, identical raw data and real change.
- HIGH, misleading success: helpers can print ERROR then Return; caller still invokes ExitAfterModification (notification + exit 0). Parser accepts surplus arguments for some forms and can skip unknown earlier args; validate exact grammar and side effects before changing exit semantics. No destructive tests against live keys.
- HIGH, lost updates: PathUtil reads and writes in separate key handles, and CLI may read/check count/contains before a second read. A concurrent change can be overwritten or make a numeric index identify another entry. Test with controlled external change; locks cannot serialize unrelated applications.
- HIGH, restore: hard-coded C:\Windows defaults are not universal and overwrite both scopes; owner previously kept that policy. Do not conflate default reset with rollback. Require explicit contract change for safer restore/preview and exact snapshots for recovery.
- HIGH, cleanup: Directory.Exists returns False for multiple conditions besides genuine absence; disconnected shares, inaccessible or unresolved-variable paths can be deleted. Normalization uses process environment even for machine entries, not the target scope's effective environment. Directory existence is checked synchronously; do not assume same physical identity or safe deletion. Consider preview/failure distinction when requested.
- HIGH, value types: WriteValue resolves unsupported existing kinds to ExpandString when invoked directly; it does not reject all non-string values before replacement. ReadValue rejects non-string data, but direct Create/Restore can bypass it. Test preserving sentinel data on failure. Export converts all values to hex(2) and omits absent values; it is not a type-preserving backup.
- MEDIUM, drive-relative comparison: NormalizeDirectoryForComparison trims separators then appends backslash to a colon suffix, so `C:` and `C:\` currently compare equal despite the comment claiming otherwise. Windows drive-relative paths are not roots. Add independent regression test before correcting this contradiction. Same applies to lexical equivalence vs actual directory identity.
- MEDIUM, export integrity: File.WriteAllText overwrites target directly; interruption or I/O failure can leave partial backup. Four values are read separately without a single consistent snapshot. Test owned temporary files, failure behavior, encoding, no import.
- MEDIUM, console integrity: ConsoleUtil parses color-like segments from interpolated data and restores colors only on normal completion. A malformed token, arbitrary path or output exception could alter diagnostics/state. Use literal vs markup separation and deterministic restoration when scoped; don't expose real environment output.
- MEDIUM, notification: SendMessageTimeout return is ignored. ExitAfterModification also broadcasts after no-op errors. Report actual storage outcome separately from notification outcome, don't guarantee all processes refreshed; fake the API in tests.
- MEDIUM, E2E timeout: StandardOutput.ReadToEnd precedes WaitForExit(60000), so a hung child or inherited pipe can defeat the timeout; async stderr alone is insufficient. Real read-only List/Export also depend on actual machine state and may be slow on network paths. Prefer synthetic orchestration tests and bounded owned subprocess verification.
- MEDIUM, sandbox cleanup: override is static, accepts arbitrary keys, restores defaults rather than previous override. Constructor partial failure and concurrent empty-parent deletion deserve review. Keep all mutations confined to unique test subtrees and ensure cleanup never deletes another process's sandbox.
- LOW/MEDIUM, legacy RegEdit: helper contains broad operations not required by PATHS. GetSubKeyPath can fail for a recognized bare hive because IndexOf("\\") is -1; other helpers need independent scope/ownership/ABI review if explicitly touched. Do not execute broad import, move, permission or shell operations as tests.
- These are review hypotheses based on inspected code, not an instruction to preserve bugs or implement every possible fix in one change. Prioritize data integrity and user control, use focused tests and document behavioral changes.
