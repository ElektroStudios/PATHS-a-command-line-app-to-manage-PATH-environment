# Command-line, help and console contracts

## Command surface
| Command | Scope and behavior |
|---|---|
| no args, `/?`, `/Help` | Help, exit 0 |
| `/L`, `/List` | List four sections: user PATH, machine PATH, user PATHEXT, machine PATHEXT; one-based indices |
| `/E`, `/Export <file>` | Write registry script to supplied file; no registry mutation |
| `/C`, `/Clean` | Clean both scopes and both variables; do not create missing values |
| `/R`, `/Restore` | Replace all four with legacy defaults (see entry semantics) |
| `/A`, `/Add [-User|-Machine] <directory>` | Add directory to specified scope, both if omitted |
| `/D`, `/Del [-User|-Machine] <directory or index>` | Remove matching directory; numeric index allowed only with explicit scope, one-based |
| `/AddExt [-User|-Machine] <extension>` | Add normalized extension, both scopes by default |
| `/DelExt [-User|-Machine] <extension>` | Remove extension by comparison; CLI is not an index-based extension remover |

- `Main.ParseArguments` uses My.Application.CommandLineArgs, currently case folding via ToLower. Preserve case-insensitive switches/aliases; use explicit ordinal comparison if revising dispatch. First argument is checked for no-value commands, other commands searched in loop, then Environment.Exit; this is not a composable multi-command grammar. Reject ambiguous/malformed arguments before any write when fixing parser. Existing scoped forms check exact count; some other forms accept trailing arguments or unknown scope-like text. Do not reinterpret a malformed command as an authorized destructive operation.
- The CLI displays indices as `00`-formatted one-based integers. Internal RemoveEntryAt and PathUtil integer overloads are zero-based. Validate 1..Count before subtracting; handle negative, zero, last, huge and invalid inputs without mutation. `/Del N` without scope is rejected by DisplayError(5).
- Actual exit codes are 0 for normal help/list/export and ExitAfterModification, 1 for argument errors/unknown command and caught UnauthorizedAccessException/SecurityException. Helpers may print errors and return to ExitAfterModification (0): a known candidate, not required success semantics. Do not silently change documented codes without regression tests and changelog where warranted. No unconditional ReadKey, Sleep or pause; preserve redirected/noninteractive operation.
- No-value errors for AddExt/DelExt must mention file extension (not directory) and include matching command example. Main catches access exceptions and emits a friendly administrator-rights diagnostic; do not automatically elevate. Preserve original meaningful exception diagnostics on unexpected failures.

## Output and help
- `HelpSection.ColorizedHelp` XML literal is live; logo contains `v1.5` and Version element `1.5`. `ShowHelp` combines its Author, Copyright, Website, Separator, Syntax, SyntaxExtra, UsageExamples. Resources/Help.txt and README are additional documentation. Keep switches/examples and version consistent; don't edit only the unused/plain text copy.
- `ConsoleUtil.WriteColoredText` parses segments split by supplied delimiter chars (normally `*`), F#/F## and B#/B## select foreground/background, -F/-B restore original colors. It restores colors after normal completion and has separate ConsoleColor overloads. Tests check no leaked markup, color restoration and text output. Do not feed untrusted user strings into formatting as though they are trusted markup; a future fix must separate literal data from control tokens and restore state in Finally.
- ListPaths checks expanded directory existence for dimming but prints original text. Do not display expanded data as the stored value. Do not sort output independently of mutation index ordering.
- Maintain English console strings, no GUI/WinForms migration, no arbitrary formatting rewrites, preserve useful explanatory comments and exact examples where tests assert them.
