---
name: paths
description: Maintain and review PATHS, the VB.NET net48 Windows command-line PATH and PATHEXT manager. Use for registry integrity, entry normalization, cleanup, export, CLI validation, tests, documentation, builds and release preparation.
---

# PATHS engineering protocol
Read the following references in full before making relevant changes. Use the actual checkout as the source of truth; historical risks are review candidates, not required behavior. Do not expand the task into unrelated rewrites.

## Required reading
- [coding-standards.md](references/coding-standards.md): complete owner conventions; console-specific applicability and project contracts take precedence.
- [repository-and-standards.md](references/repository-and-standards.md): architecture, baseline and dependencies.
- [safe-registry-boundaries.md](references/safe-registry-boundaries.md): mandatory even for reviews and tests.

## Additional references by task
| Task | Read |
|---|---|
| Entry manipulation, comparison, ordering, defaults | [entry-semantics.md](references/entry-semantics.md) |
| Registry access, export, notification and failure handling | [registry-and-export.md](references/registry-and-export.md) |
| CLI parsing, help, output and exit status | [cli-and-console.md](references/cli-and-console.md) |
| Test design, isolation, build and verification | [testing-and-verification.md](references/testing-and-verification.md) |
| Regression prevention and auditing | [lessons-and-regressions.md](references/lessons-and-regressions.md) |
| Delivery, versioning and CI | [delivery-and-release.md](references/delivery-and-release.md) |

## Definition of done
- Validate scope, actual value name, input and ordering before any mutation. Preserve raw registry values and avoid damaging unrelated data; explicitly describe partial failure.
- Maintain command aliases, one-based CLI versus zero-based internal indices, help and actual exit-code contract. No unconditional pause or GUI dependency.
- Prove changed logic using independent expectations, synthetic data and safe registry fixtures. Never run destructive production commands in the ordinary test suite. Report native integration separately.
- Check versioning and project registration; preserve existing documentation and unrelated working-tree changes. No unrequested release or real system modifications.
