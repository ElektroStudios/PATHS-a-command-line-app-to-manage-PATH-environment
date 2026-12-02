# PATHS

## Mandatory project skill
Use `paths` for all work on this repository: implementation, review, bug fixes, refactoring, tests, documentation, build and release preparation.
Select exactly one local copy, using native discovery when available:
- OpenAI Codex and compatible agents: `.agents/skills/paths/SKILL.md`.
- Claude Code: `.claude/skills/paths/SKILL.md`.
- Other agents: use their supported discovery mechanism or the `.agents/skills/` copy.
If the preferred copy is unavailable, use the identical alternative. Never load both copies. Resolve references relative to the selected skill. Report missing instructions; do not invent compliance.

## Non-negotiable requirements
- Read the complete coding standards, repository map and safety boundaries before work; read the relevant additional references. Current explicit user instructions and intentional project contracts override general defaults.
- Never test mutations against the real user or machine PATH/PATHEXT. Use synthetic entries and the temporary HKCU registry sandbox; do not run destructive CLI commands, import generated registry scripts, elevate privileges or broadcast environment changes as routine tests.
- Preserve PATH/PATHEXT identity, scope, raw variable references, entry order and value-kind semantics. Never treat a failed or partial registry update as a clean success. Distinguish the existing restore policy and export format from lossless backup/rollback.
- Keep the command-line application scriptable. Preserve actual net48 compatibility, MSTest and the classic project registration. Do not mix in DevCase's separate public API or unrequested dependencies.
- Preserve unrelated work, existing useful comments and user-owned files. Respect static-only requests. Report actual build/test results and all limitations; never infer Windows execution from a portable harness.
- Keep both technical skill copies byte-identical. Private NOTES.md is local reference material only: do not load it as technical instruction, publish it, stage it or copy it to shared instructions. Do not change .gitignore for it. Never commit, push or release without explicit authorization.
