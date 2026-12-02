# Test architecture and verification

- Actual test project: `Source/PATHS.Tests/PATHS.Tests.vbproj`, net48, MSTest 4.5.2, Test SDK 18.11.0, project reference to actual PATHS.exe, AnyCPU, Prefer32Bit false. Assembly-level DoNotParallelize protects shared registry redirect and console state. Keep MSTest 4 assertions (`Assert.ThrowsExactly`, `Assert.HasCount`, etc.) where supported; no xUnit conversion or invented API.
- Current source has 127 TestMethod and 159 DataRow attributes in seven test classes. Counts are source inventory, not executed results. `TestCategories.Registry` and `EndToEnd` are the actual category strings; uncategorized tests are intended for pure logic, not a universal proof of platform independence.

| Test file | Coverage |
|---|---|
| `PathUtilEntryTests.vb` | Split/join, explicit invalid chars, comparisons, add/remove, clean/order, defaults, kind resolution |
| `PathUtilRegistryTests.vb` | Independent names/scopes, raw data, kinds, missing/empty, index bounds, sandbox writes |
| `PathUtilExportTests.vb` | Independent hex decoding, wrapping, Unicode, names and absent/empty distinction |
| `RegEditTests.vb` | Root/subkey helpers and sandbox value/subkey operations, not general destructive registry tools |
| `ConsoleUtilTests.vb` | Markup/console state and output |
| `HelpSectionTests.vb` | Help text/aliases/version consistency |
| `EndToEndTests.vb` | Real app executable: help, invalid args, List and Export |

- `RegistrySandbox` creates two owned HKCU subkeys under a unique GUID; constructor redirects PathUtil and Dispose restores default paths, deletes only owned tree and attempts to remove empty parent. Never point either scope at actual Environment. Dispose in Using/Finally, ensure test setup failures cannot leave unsafe redirect active, do not nest or run in parallel. Parent cleanup races with other processes are a candidate; never delete all sandboxes by wildcard.
- E2E obtains PATHS.exe next to `GetType(PathUtil).Assembly.Location`, launches without shell, redirects stdout/stderr and checks exit code. Keep the executable copied by actual project reference/build; don't silently replace it with a stub. Read-only commands can read actual environment; tests must not export it into persistent artifacts. Export path is unique and removed in Finally. Never import it. Current timeout is checked after blocking stdout ReadToEnd: improve if scoped; bounded asynchronous pipe draining and termination of only owned test process are required for new process tests.
- Preserve tests for PATHEXT deletion with untouched PATH, both deletion overloads, raw percent variables, REG_SZ/REG_EXPAND_SZ rules, missing/empty export, first/last/negative indices, no ordering changes. Add cases for non-string existing values, permission failures/partial commit, unknown variables or inaccessible directories, parser side effects, scope-specific behavior and no-op writes when those areas are changed. Expected values must be independent of production implementation.
- Test clean with injected existence predicate; do not delete real paths or depend on drive layout. If changing environment variables in a test process, restore original state in Finally. Prefer synthetic variable expansions, no real user data in diagnostics. Restore console writer and colors on every path. Do not depend on registry order or current culture without explicit fixtures.

## Windows verification procedure (only when build/test authorized)
Use a Visual Studio Developer PowerShell 5.1 session with .NET Framework 4.8 targeting pack and NuGet available. Inspect the tests for safety first. The following commands build the real solution and initially exclude native registry and process integration. Run in a disposable Windows environment for the full suite. Do not execute production mutation commands.
```powershell
$solution = (Resolve-Path -LiteralPath 'Source\PATHS.sln').Path
nuget restore "$solution"
if ($LASTEXITCODE -ne 0) { throw 'NuGet restore failed.' }
msbuild "$solution" /p:Configuration=Release /p:Platform=AnyCPU /m
if ($LASTEXITCODE -ne 0) { throw 'MSBuild failed.' }
$results = Join-Path ([System.IO.Path]::GetTempPath()) ('PATHS.Tests-' + [Guid]::NewGuid().ToString('N'))
dotnet test "$solution" -c Release --no-build --filter 'TestCategory!=Registry&TestCategory!=EndToEnd' --logger 'trx;LogFileName=paths-pure.trx' --results-directory "$results"
if ($LASTEXITCODE -ne 0) { throw 'Filtered tests failed.' }
# Full suite only after confirming sandbox isolation and safe E2E arguments:
# dotnet test "$solution" -c Release --no-build --logger 'trx;LogFileName=paths-full.trx' --results-directory "$results"
```
- Inspect actual TRX counters, individual failures/skips and runner exit status; zero tests is not success. Report exact test filter, runtime, platform and whether app was built. A portable harness can prove selected pure logic only, not Windows registry access, console behaviors or net48 execution.
- Historical conversation reports 189/189 pure cases under temporary net8 harness and net48 compilation; registry (~35) and E2E (~32) cases were not run there. These are historical claims, not results from current preparation. Never claim all ~256 cases pass based on that account.
