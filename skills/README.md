# Skills (the commons catalog)

The shared, portable skill cores live here, one directory per skill, each with a
`SKILL.md` plus optional siblings / `references/` / `assets/`. See
[FORMAT.md](../FORMAT.md) for the format and the portable-core rules.

This is the layout the `gh skill` publisher discovers (`skills/<name>/SKILL.md`).
A consuming repository vendors a copy into its own `.agents/skills/` (the
host-read location) with `gh skill install`.

| Skill | Trigger phrasing | Notes |
| ----- | ---------------- | ----- |
| [security-review](./security-review/SKILL.md) | "assess for security vulnerabilities", "do a security review", "check for ReDoS / DoS", "audit untrusted input handling"; input that crosses a network, privilege, or third-party trust boundary; new or altered `unsafe` / `Unsafe.*` / `MemoryMarshal.*` / `Marshal.*` or native interop use | Portable core with an optional overlay for the repository's threat model. Classifies input before judging it; read-only until a fix is approved. |
| [scratch-buffer-strategy](./scratch-buffer-strategy/SKILL.md) | choosing a scratch-buffer strategy (zeroed `stackalloc` vs `[SkipLocalsInit]` vs `BufferScope<T>` vs `ArrayPool` rental), "should I rent or stackalloc?", net481/net10 size crossovers | Portable core with an optional overlay. Bundles `references/arraypool-performance.md` (the measured net481/net10 backing data). |
| [manage-skills](./manage-skills/SKILL.md) | find, create, install, review, update, or remove a skill; choose scope, overlays, provenance, or synchronization | Portable core with an optional overlay. Covers ownership, integration mechanisms, validation, and lifecycle management. |
| [dotnet-polyfills](./dotnet-polyfills/SKILL.md) | "use a modern .NET API on .NET Framework", setting up PolySharp or the official downlevel packages (`System.Memory`, `Microsoft.Bcl.*`), "which package supplies this type downlevel", "is this already polyfilled" | Portable core with an optional overlay. Bundles `references/packages.md`; names `KlutzyNinja.Touki` as an additive source. |
| [csharp-nullability-remediation](./csharp-nullability-remediation/SKILL.md) | "remove null-forgiving operators", "fix a diagnostic that bans null forgiveness", "replace `null!` / `default!`", reduce suppressions, or fix nullable warnings exposed after deleting `!` | Portable core with an optional overlay. Requires a compiler probe before nontrivial remediation and validates public metadata, generic contracts, protocol state, and hot-path changes. |
| [cswin32-interop](./cswin32-interop/SKILL.md) | "replace `[DllImport]` with CsWin32", generated `PInvoke.*` / Win32 types, native ownership and size units, platform / TFM guards, or public owner/extender composition | Portable core with an optional overlay. General P/Invoke layer; required by `cswin32-com`. |
| [cswin32-com](./cswin32-com/SKILL.md) | struct-based COM with `ComScope`, `IID.Get`, raw vtables, activation, `IComIID`, caller-owned CCW references, `Advise` / `Unadvise`, or cross-assembly CCWs | Portable core with an optional overlay. Requires `cswin32-interop` for the shared blittable-signature and P/Invoke rules. |
| [il-copy-inspection](./il-copy-inspection/SKILL.md) | "find struct copies", "is this a defensive copy", "check for boxing in IL", "did the compiler emit a copy here", "audit a `[NonCopyable]` type after build" | Portable core with an optional overlay. Bundles `references/copy-opcodes.md`; post-build counterpart to a source analyzer. |
| [roslyn-analyzers](./roslyn-analyzers/SKILL.md) | build Roslyn analyzers, code fixes, or suppressors; analyzer Fix All, analyzer enablement, or analyzer performance; runtime performance uses `performance-testing` | Portable core with an optional overlay. Existing mechanisms are advisory; deep dives cover design, validation, and analyzer performance. |
| [powershell-engineering](./powershell-engineering/SKILL.md) | design, implement, test, or review PowerShell; choose the implementation boundary, validate structured data and PowerShell value shapes, design Pester 6 tests with negative controls, observe native processes, streams, environment, and filesystem behavior, prove minimum-host and cross-platform claims, review component-owned coverage, static-analysis suppressions, generated or packaged-script drift, and final-tree PowerShell validation receipts; preserve or explicitly break public command contracts; application performance uses `performance-testing`, and mechanical Pester 5-to-6 migration uses upstream `pester-migration` guidance | Portable core with an optional overlay. Current guidance covers boundary selection, API compatibility, structured-data type semantics, Pester test design, native boundaries, platform evidence, coverage ownership, static analysis, generated scripts, and review evidence. |
| [fuzz-testing](./fuzz-testing/SKILL.md) | "add a fuzz target", "run the fuzzer", "install the fuzzing prerequisites", "promote a crashing input into a regression test" | Portable core with an optional overlay. Bundles `references/running.md`; requires an existing fuzz harness. |
| [create-pr](./create-pr/SKILL.md) | "make a PR", "prepare a PR", "open a pull request", "push and PR", publish in-progress work for review | Portable core with an optional overlay. Enforces the publish gate and defers exact client tools to `host-adapters.md`. |
| [address-pr-feedback](./address-pr-feedback/SKILL.md) | "address the review", "fix the comments", "address Copilot's feedback", "fix the CI failure", post-PR follow-up | Portable core with an optional overlay. Post-PR counterpart to `create-pr` with the same publish gate. |
| [pre-pr-self-review](./pre-pr-self-review/SKILL.md) | self-review before opening a PR, "review my code change / PR candidate", after a reviewer flags issues that should have been caught | Portable core with an optional overlay. Checklist of recurring multi-targeted-polyfill mistakes. |
| [agent-files-review](./agent-files-review/SKILL.md) | review or validate changes to agent customization files (`AGENTS.md`, `*.instructions.md`, `*.prompt.md`, `*.agent.md`, `SKILL.md`), "fix the agent-files CI failure" | Portable core with an optional overlay. Sibling `frontmatter.md`; pairs with `manage-skills`. |
| [performance-testing](./performance-testing/SKILL.md) | "how long does this take", "how much memory", "where is time spent", "make this faster", add / run BenchmarkDotNet benchmarks, evaluate allocations, profile a hot method | Portable core with an optional overlay. BenchmarkDotNet authoring, bounded optimization investigations, running, and drill-down; requires an existing perf project. |
| [code-coverage](./code-coverage/SKILL.md) | "check code coverage", "increase coverage", "find untested code", "add coverage reporting", "set a coverage threshold", "fix a coverage drop" | Portable core with an optional overlay. Validates report scope, ranks uncovered risk, closes meaningful gaps, and sets realistic project and changed-code gates without treating a percentage as test quality. |
| [framework-jit-optimization](./framework-jit-optimization/SKILL.md) | optimize a `net481` / .NET Framework hot path, specialize a generic for primitives, diagnose a Framework micro-benchmark regression; the `net10` vectorization / intrinsics counterpart too | Portable core with an optional overlay. Cross-TFM codegen fundamentals; use `performance-testing` for harness mechanics. |
| [engineering-baseline](./engineering-baseline/SKILL.md) | "create a new repository" / "scaffold a CLI tool or library" with CI, packaging, and governance, or "ensure this repo follows modern engineering best practices" / "audit this repository" / "bring this repo up to standard" | Portable core with an optional overlay. Nine-domain assessment plus tested greenfield scaffolding; remote actions require confirmation. |
| [github-actions-cost-optimization](./github-actions-cost-optimization/SKILL.md) | "reduce CI cost / spend / minutes", optimize GitHub Actions triggers, matrices, runners, caches, artifacts, or automatic versus scheduled/manual checks | Portable core with an optional overlay. Models actual and normalized Actions cost without weakening validation; application runtime performance remains `performance-testing`. |
| [code-comprehension](./code-comprehension/SKILL.md) | "review this for readability", "is this too complex", "reduce nesting / cognitive load", "what is a reasonable method length / parameter count / nesting depth", judging whether code will be hard to understand | Portable core with an optional overlay. Bundles research and binds local style in the overlay. |
| [technical-writing](./technical-writing/SKILL.md) | "draft this issue", "rewrite this email", "tighten this explanation", "review this note before publishing"; creating durable human-facing prose; the final text check before a publishing workflow | Portable core with an optional overlay. Draft, revise, review, and pre-publication modes; grounding and authority remain hard gates, and the skill never publishes. |
| [user-voice](./user-voice/SKILL.md) | "capture how I write", "build my voice profile", "hand voice research to another agent", "audit / migrate / install my private voice skill", connect a personal voice profile to technical-writing | Portable lifecycle and privacy workflow. Creates only local private candidates, audits verified private source and user-scope installation, and keeps every personalized profile out of the commons. |
| [winui-win32-hosting](./winui-win32-hosting/SKILL.md) | "host WinUI in Win32", "embed a WinUI control in an HWND", set up or debug `DesktopWindowXamlSource`, XAML Islands, dispatcher/message/focus/DPI/airspace/accessibility/packaging/lifetime integration | Portable core with an optional overlay. Includes a build-tested raw host, four Priority 0 guides, deeper boundary guidance, an official source map, and the remaining documentation roadmap. |
| [windows-acls](./windows-acls/SKILL.md) | "where should this config / cache / state file go", "is ProgramData safe", "how do I ACL this folder", "can a standard user tamper with this", reviewing `DirectorySecurity` / `SetOwner` / `SetAccessRuleProtection`, ACL tests that only fail off CI | Portable core with an optional overlay. Location choice for per-user and machine state, root-anchored trust validation, and the elevated-CI testing trap; bundles measured research and a documentation index. |
| [dotnet-file-creation](./dotnet-file-creation/SKILL.md) | "where do I save this", "am I saving this right", global/user app settings, roaming/non-roaming, machine defaults/policy, "check my code to make sure I'm following best practices for IO", "where should this temp file go", "make this file user-only", safe overwrite/deletion, `UnixCreateMode`, CA1416 on a file API | Ordinary .NET applications first. Design and read-only audit routes share settings scope, roaming, defaults/overrides, and policy rules. Simple recipes have explicit limits and hardening triggers; audits separate defects, conditional risks, and accepted tradeoffs. |
| [dotnet-pipes](./dotnet-pipes/SKILL.md) | "write a named-pipe server/client", choose named versus anonymous pipes, `System.IO.Pipes`, secure or reliable pipe setup, "audit this pipe code", diagnose pipe connection failures, hangs, access errors, disposal races, or remote SMB behavior | Portable core with an optional overlay. Routes design and implementation, a pipe-specific audit subskill, a troubleshooting subskill, deterministic test guidance, and a public-API-only research ledger. |

## Routing boundaries

`technical-writing` owns prose whose wording is part of a human-facing
deliverable and the final content check before publication. Use
`code-comprehension` for source-code readability, `agent-files-review` for
customization behavior and file correctness, and `pre-pr-self-review` for code,
test, and diff-to-PR factual checks. When more than one applies, settle the
domain facts and behavior first, then run the prose review. The workflow that
publishes the artifact keeps its own approval gate and remote action.

`user-voice` owns the lifecycle of a private personal profile: consented source
capture, manual data-gathering handoff, de-identification, audit, migration,
private source controls, personal installation, and retirement. It does not
draft ordinary prose. `technical-writing` owns the shared fact, authority,
comprehension, and tone gates and conditionally invokes an installed personal
`user-voice-profile` for attributed first-person realization. The personalized
runtime skill is never a commons core or public dependency.

`csharp-nullability-remediation` owns removing or auditing null-forgiving
operators and repairing nullable contracts exposed by that work.
`roslyn-analyzers` owns authoring the diagnostic that reports the syntax,
`dotnet-polyfills` owns making nullable-analysis attributes available on older
targets, and `performance-testing` owns measurement when a remediation changes
a hot path. Join `security-review` when the assumption crosses unsafe,
deserialization, reflection, interop, or untrusted-input boundaries.

`engineering-baseline` decides whether a repository has coverage collection and
an appropriate changed-code gate as part of a broad repository audit or
scaffold. `code-coverage` owns a coverage-specific request: validating and
interpreting reports, finding meaningful gaps, adding coverage-driven tests,
and selecting or repairing thresholds. A request to audit the whole repository
starts with `engineering-baseline`; a request about the coverage system or
number starts with `code-coverage`. For PowerShell, `powershell-engineering` owns
collector ownership, coverage exceptions, and gate decisions.

## Portfolio contract

<!-- portfolio-matrix:start -->
<!-- Generated by tools/Update-SkillCatalog.ps1. Do not edit this block by hand. -->
| Skill | Applicability | Binding | Risk | Maturity | Requires | Related |
| ----- | ------------- | ------- | ---- | -------- | -------- | ------- |
| [address-pr-feedback](./address-pr-feedback/SKILL.md) | `git-github` | `optional-overlay` | `remote-write` | `canary` | `technical-writing` | `create-pr`, `pre-pr-self-review`, `agent-files-review` |
| [agent-files-review](./agent-files-review/SKILL.md) | `agent-customization` | `optional-overlay` | `local-write` | `canary` | - | `manage-skills`, `technical-writing` |
| [code-comprehension](./code-comprehension/SKILL.md) | `universal` | `optional-overlay` | `advisory` | `canary` | - | `pre-pr-self-review` |
| [code-coverage](./code-coverage/SKILL.md) | `universal` | `optional-overlay` | `local-write` | `experimental` | - | `engineering-baseline`, `pre-pr-self-review`, `security-review`, `fuzz-testing`, `github-actions-cost-optimization`, `powershell-engineering` |
| [create-pr](./create-pr/SKILL.md) | `git-github` | `optional-overlay` | `remote-write` | `canary` | `technical-writing` | `pre-pr-self-review`, `address-pr-feedback` |
| [csharp-nullability-remediation](./csharp-nullability-remediation/SKILL.md) | `dotnet` | `optional-overlay` | `local-write` | `experimental` | - | `dotnet-polyfills`, `performance-testing`, `pre-pr-self-review`, `roslyn-analyzers`, `security-review` |
| [cswin32-com](./cswin32-com/SKILL.md) | `dotnet` | `optional-overlay` | `local-write` | `canary` | `cswin32-interop` | `security-review`, `il-copy-inspection` |
| [cswin32-interop](./cswin32-interop/SKILL.md) | `dotnet` | `optional-overlay` | `local-write` | `canary` | - | `cswin32-com`, `dotnet-polyfills`, `scratch-buffer-strategy`, `security-review` |
| [dotnet-file-creation](./dotnet-file-creation/SKILL.md) | `dotnet` | `optional-overlay` | `local-write` | `canary` | - | `windows-acls`, `security-review` |
| [dotnet-pipes](./dotnet-pipes/SKILL.md) | `dotnet` | `optional-overlay` | `local-write` | `canary` | `technical-writing` | `security-review`, `performance-testing`, `cswin32-interop` |
| [dotnet-polyfills](./dotnet-polyfills/SKILL.md) | `dotnet-framework` | `optional-overlay` | `local-write` | `canary` | - | `pre-pr-self-review`, `framework-jit-optimization` |
| [engineering-baseline](./engineering-baseline/SKILL.md) | `dotnet` | `optional-overlay` | `remote-write` | `canary` | `technical-writing` | `manage-skills`, `security-review`, `create-pr`, `github-actions-cost-optimization`, `code-coverage` |
| [framework-jit-optimization](./framework-jit-optimization/SKILL.md) | `dotnet-framework` | `optional-overlay` | `local-write` | `canary` | - | `performance-testing`, `scratch-buffer-strategy`, `pre-pr-self-review` |
| [fuzz-testing](./fuzz-testing/SKILL.md) | `dotnet-project-gated` | `optional-overlay` | `local-write` | `canary` | - | `security-review`, `pre-pr-self-review` |
| [github-actions-cost-optimization](./github-actions-cost-optimization/SKILL.md) | `git-github` | `optional-overlay` | `local-write` | `canary` | - | `engineering-baseline`, `security-review` |
| [il-copy-inspection](./il-copy-inspection/SKILL.md) | `dotnet` | `optional-overlay` | `advisory` | `canary` | - | `roslyn-analyzers`, `framework-jit-optimization`, `performance-testing`, `scratch-buffer-strategy` |
| [manage-skills](./manage-skills/SKILL.md) | `universal` | `optional-overlay` | `remote-write` | `canary` | `agent-files-review`, `technical-writing` | - |
| [performance-testing](./performance-testing/SKILL.md) | `dotnet-project-gated` | `optional-overlay` | `local-write` | `canary` | - | `framework-jit-optimization`, `scratch-buffer-strategy`, `pre-pr-self-review` |
| [powershell-engineering](./powershell-engineering/SKILL.md) | `universal` | `optional-overlay` | `local-write` | `experimental` | - | `performance-testing`, `security-review`, `pre-pr-self-review` |
| [pre-pr-self-review](./pre-pr-self-review/SKILL.md) | `universal` | `optional-overlay` | `local-write` | `canary` | - | `create-pr`, `address-pr-feedback`, `security-review`, `performance-testing`, `technical-writing` |
| [roslyn-analyzers](./roslyn-analyzers/SKILL.md) | `dotnet-project-gated` | `optional-overlay` | `local-write` | `canary` | - | `performance-testing`, `security-review`, `pre-pr-self-review`, `il-copy-inspection` |
| [scratch-buffer-strategy](./scratch-buffer-strategy/SKILL.md) | `dotnet-framework` | `optional-overlay` | `advisory` | `canary` | - | `performance-testing`, `framework-jit-optimization` |
| [security-review](./security-review/SKILL.md) | `universal` | `optional-overlay` | `local-write` | `canary` | - | `pre-pr-self-review`, `performance-testing`, `fuzz-testing` |
| [technical-writing](./technical-writing/SKILL.md) | `universal` | `optional-overlay` | `local-write` | `canary` | - | `agent-files-review`, `code-comprehension`, `pre-pr-self-review`, `user-voice` |
| [user-voice](./user-voice/SKILL.md) | `universal` | `none` | `local-write` | `experimental` | `manage-skills` | - |
| [windows-acls](./windows-acls/SKILL.md) | `dotnet` | `optional-overlay` | `local-write` | `canary` | - | `dotnet-file-creation`, `security-review`, `cswin32-interop` |
| [winui-win32-hosting](./winui-win32-hosting/SKILL.md) | `dotnet` | `optional-overlay` | `local-write` | `canary` | - | `cswin32-com`, `cswin32-interop`, `security-review` |
<!-- portfolio-matrix:end -->
