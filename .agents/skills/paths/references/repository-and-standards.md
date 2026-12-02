# Repository map and current configuration

## Inspected baseline
- Repository: `https://github.com/ElektroStudios/PATHS-a-command-line-app-to-manage-PATH-environment`; master revision `156bf6a8b0403ee3acf8bf801372df35ec455526`, version 1.5.0.0. Reviewed the supplied complete archive, README, changelog, 18 commit messages/bodies and the relevant first part of the historical conversation. All 28 inspected remote blob hashes match the supplied files (raw or normalized CRLF/LF). Physical clone was blocked by DNS; no build or live Windows execution was performed for this protocol.
- PATHS is a Windows console application managing persistent user and machine PATH and PATHEXT registry values, not the current process's environment, a shell command resolver or a general registry editor. No WinForms, theme or GUI policy is applicable.
- `Source/PATHS.sln`: classic `Source/PATHS/PATHS.vbproj` (Exe, .NET Framework 4.8, root namespace/assembly PATHS, startup `PATHS.UserInterface.Main`, AnyCPU, Prefer32Bit false) and SDK-style `Source/PATHS.Tests/PATHS.Tests.vbproj` (net48, assembly/root namespace PATHS.Tests, strict options, project reference to the real app).
- Main project-wide Option Explicit On, Option Strict Off, Option Infer On, Option Compare Binary are legacy defaults; keep strict per-file conventions for authored code. Release currently has DefineDebug=true; review deliberately if changing build flags, not as a side effect of a fix.
- Main project contains only framework references (System, System.Xml, System.Core, System.Xml.Linq). No active PackageReference, packages.config, System.Resources.Extensions or legacy HintPath imports. Do not add a resource package to work around an unrelated toolchain problem. Sonar passes `GenerateResourceUsePreserializedResources=false` to MSBuild.
- Tests use Microsoft.NET.Test.Sdk 18.11.0, MSTest.TestAdapter and MSTest.TestFramework 4.5.2, Microsoft.NETFramework.ReferenceAssemblies 1.0.3 (private assets). Preserve MSTest rather than imposing xUnit. `InternalsVisibleTo("PATHS.Tests")` is deliberate.

## Source map (relative to Source/PATHS)
| Path | Responsibility |
|---|---|
| `Tools/PathUtil.vb` | Registry scope, raw read/write, value kinds, defaults, pure entry manipulation, export, change notification, Friend test redirection |
| `Tools/RegEdit.vb` | Legacy general registry helpers; PathUtil uses GetRootKey/GetSubKeyPath for opening keys, not the old generic write methods |
| `UserInterface/Main.vb` | CLI command dispatch, scope selection, index conversion, operation orchestration, diagnostics, exit status |
| `UserInterface/HelpSection.vb` | Active colorized XML-literal help and logo/version |
| `Tools/ConsoleUtil.vb` | Color-delimited text and ConsoleColor overloads |
| `Resources/Help.txt` | Plain help reference; keep synchronized with actual runtime help where affected |
| `My Project/AssemblyInfo.vb` | AssemblyVersion, AssemblyFileVersion, neutral language, friend assembly |
| `My Project/Resources.resx`, generated files, app.config | Existing resources/configuration; do not regenerate or rewrite without need |

## Scope and compatibility
- The 19 VB files use UTF-8 BOM and CRLF. Preserve encoding, exact paths, classic Compile Include entries, resource generators and solution mappings. SDK-style tests discover new source files automatically.
- The historical conversation changes subject after the owner confirms PATHS is finished. Subsequent requests concern `UtilEnvironmentPath` in a separate reusable DevCase API. Do not import its `RegistryScope`, UtilRegistry dependency, 23-member API, method names or index exception contracts into this application. The general lesson is to preserve scope and not add public APIs or P/Invoke layers without need.
- Existing `RegEdit` contains broad registry operations, including import/export, copy/move, permissions and launching Regedit; these are not PATHS CLI features. Do not exercise or refactor those unrelated operations as a side effect of an entry-manipulation task.
