---
name: code-coverage
description: Measure, interpret, improve, and gate code coverage without treating a percentage as test quality. Use when asked to "check code coverage", "increase coverage", "find untested code", "add coverage reporting", "set a coverage threshold", "fix a coverage drop", or design project and patch coverage policy. Covers line and branch coverage, report integrity, exclusions, multi-run merging, risk-ranked gap closure, and realistic targets. Not for coverage-guided fuzzing or runtime performance measurement.
license: MIT
compatibility: Requires the repository's test runner and a coverage collector; CI gating may require a coverage service or report-processing tool.
metadata:
  portability: portable
  applicability: universal
  binding: optional-overlay
  risk: local-write
  maturity: experimental
  requires: none
  related: engineering-baseline, pre-pr-self-review, security-review, fuzz-testing, github-actions-cost-optimization, powershell-engineering
---

# Code coverage

If `overlay.md` exists beside this file, read it before acting; it contains
repository-specific bindings. This core remains usable without it.

Use coverage to find code whose behavior has not been exercised, not to grade
the quality of a test suite. A high percentage can come from weak assertions;
a low percentage can hide either serious risk or intentionally untested glue.
The useful question is which behavior remains uncovered and whether that risk
is acceptable.

## Boundaries

- This skill owns coverage collection, report validity, gap analysis, target
  selection, coverage-driven tests, and coverage gates.
- Use the ordinary test workflow for a request that only asks to test one known
  behavior and does not require measuring or changing coverage policy.
- Use a fuzz-testing workflow for coverage-guided input generation. Fuzzer
  path discovery and corpus growth are not line or branch coverage reporting.
- Use a performance-testing workflow for latency, throughput, allocation, or
  profiler questions. Instrumented coverage runs are not performance evidence.
- Use a PowerShell-engineering workflow, when available, for coverage of
  PowerShell code: which collector owns each script or child process, exceptions,
  and whether a gate is appropriate. Its rules take precedence over this skill's
  defaults there. Keep PowerShell and managed-code results separate.
- Use a security-review workflow to decide which abusive-input behaviors need
  tests; use this skill to verify that the resulting paths are exercised.
- Use an engineering-baseline workflow to decide whether a repository has a
  coverage gate at all; use this skill to design, validate, or improve that gate.

## Non-negotiable rules

- **State the denominator before the percentage.** Name the source revision,
  production modules and files, test suites, configuration, runtimes or
  platforms, exclusions, collector, metric, and merge strategy represented by
  the report. "85% coverage" without that scope is not an interpretable claim.
- **Reject invalid runs.** Do not use a report as a complete baseline,
  comparison, or gate result when declared tests failed, no coverable code was
  found, output may be stale, expected test hosts are missing, source paths do
  not match the revision, or merged inputs describe incompatible source
  snapshots or scopes. A partial report may be inspected diagnostically only
  when it is labeled incomplete and its narrower scope is explicit. Have the
  pipeline block upload and gating for an invalid run, so an old report cannot
  stand in for it.
- **Do not improve coverage by shrinking the denominator.** Exclude generated,
  vendored, or structurally untestable code only with a specific rationale.
  Never exclude ordinary difficult code, lower a threshold, or remove a test
  suite merely to make the number pass.
- **Prefer behavior and branch evidence.** Line coverage shows execution, not
  whether an assertion could detect a defect. Cover outcomes, boundaries,
  failure paths, and independent decisions; inspect branch coverage when the
  collector can report it.
- **Use targets as ratchets, not universal quality scores.** Protect changed
  code and prevent unexplained project regressions. Do not impose 100% or any
  other project-wide number without repository evidence and an explicit cost
  and risk rationale.

## Workflow

1. **Define the question.** Distinguish a one-time measurement, an uncovered-risk
   review, a request to add tests, a coverage regression, collector/reporting
   setup, and a policy or threshold decision.
2. **Inventory the measurement path.** Locate test projects, test commands,
   collectors, settings, report generators, CI upload/status configuration,
   exclusions, and every run merged into the published result. Prefer the
   repository's existing stack over introducing another collector.
3. **Write the measurement contract.** Record the revision and expected modules,
   source roots, suites, configurations, metrics, platforms, and output files.
   Decide whether separate environments should merge into one logical report or
   remain separately labeled. Follow [measurement-integrity.md](measurement-integrity.md)
   before trusting or combining reports.
4. **Collect fresh evidence.** Use a clean or uniquely named result directory,
   run the complete declared suite, preserve the process exit code, and parse
   the report with a structured reader. Confirm that expected reports exist and
   contain positive coverable line counts wherever code is expected, and branch
   counts where the collector reports them for code with decisions, before
   calculating percentages.
5. **Classify gaps by risk.** Start with changed code, public contracts,
   decisions and exception paths, security boundaries, parsers, state changes,
   and prior defects. Separate meaningful gaps from generated code, dead code,
   platform-only paths, defensive impossibilities, and collector artifacts. Use
   [closing-gaps.md](closing-gaps.md) for the ranking and test-quality checks.
6. **Close meaningful gaps.** Add the smallest tests that prove observable
   behavior and would fail for a plausible defect. Cover both sides of decisions
   and values at, below, and above important boundaries. Delete genuinely dead
   code rather than testing it only to raise the score.
7. **Choose or revise gates.** Establish a stable baseline before blocking.
   Prefer a changed-code gate plus a project ratchet; allow tolerance only for
   demonstrated report variance. Record why the chosen target fits the codebase,
   risk, test cost, and current baseline. See
   [targets-and-gates.md](targets-and-gates.md) for the decision procedure.
8. **Re-run the same contract.** Confirm tests pass, reports are fresh and
   complete, the denominator did not narrow unexpectedly, targeted gaps closed,
   and unrelated coverage did not regress. Broaden validation when shared test
   infrastructure or CI configuration changed.
9. **Report the result.** State scope and validity first, then line and branch
   results, important uncovered risks, tests or configuration changed, gate
   behavior, and remaining limitations. Never claim test quality from the
   percentage alone.

## Completion

The work is complete when the requested coverage question is answered by a
fresh, scope-labeled report; invalid or missing evidence is surfaced rather than
papered over; meaningful gaps are tested or explicitly dispositioned; and any
new gate has a baseline, rationale, and reproducible local or CI check.

## Sub-pages

- [measurement-integrity.md](measurement-integrity.md) - scope manifests,
  fresh-output checks, structured parsing, compatible merging, and denominator
  drift.
- [targets-and-gates.md](targets-and-gates.md) - project, patch, branch, and
  component policies; baseline establishment; realistic starting points; and
  ratcheting.
- [closing-gaps.md](closing-gaps.md) - risk-ranked uncovered code, meaningful
  test design, exclusions, dead code, and mutation-testing escalation.
- [references/research.md](references/research.md) - source authority,
  supported conclusions, limitations, and the derivation of this skill's
  numeric heuristics.
