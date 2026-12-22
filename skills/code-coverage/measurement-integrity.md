# Measurement integrity

Coverage percentages are comparable only when they describe the same source
universe and compatible execution. Establish that contract before collecting,
merging, or comparing reports.

## Scope manifest

Record the smallest manifest that makes the result reproducible:

| Field | Evidence to retain |
| --- | --- |
| Question | One-time measurement, regression, gap review, test addition, or gate decision |
| Source | Repository revision and whether the worktree differs from it |
| Build | Configuration, binary identity when available, instrumentation mode, and relevant compile-time options |
| Production scope | Included modules, packages, source roots, and coverable file count |
| Test scope | Expected test projects, suites, hosts, filters, and discovered/executed counts |
| Environment | Runtime, target, operating system, architecture, and required services or fixtures |
| Collector | Product, version, metric semantics, settings file, and output format |
| Metric semantics | Line sequence points, partial-line treatment, branch or condition model, and generated-branch filters |
| Exclusions | Modules, paths, attributes, generated code, and the rationale for each class |
| Outputs | Unique result directory, raw report names, and generated summary names |
| Merge model | Inputs, source identity, path normalization, deduplication semantics, and intended union |

Do not infer scope from a report file name. Read collector settings, CI commands,
and report contents. A solution test command may instrument one production
module, while one test project may exercise several modules without collecting
them.

## Fresh collection procedure

1. Inspect the repository's existing runner, collector, settings, report
   generator, and CI status provider. Add a new tool only when the current stack
   cannot answer the stated question.
2. Use a unique result directory for the run. If the repository instead reuses
   a fixed generated directory, remove only that known output after confirming
   it contains no user-authored or untracked evidence.
3. Build the declared configuration and source revision. Do not combine a fresh
   test run with binaries or symbols from another revision.
4. Run every expected host and preserve each exit code. An aggregate command can
   hide a host that failed to start, discovered no tests, or produced no report.
   A successful independent subreport can retain a separately labeled narrower
   scope, but it cannot stand in for the failed declared aggregate.
5. Parse machine-readable reports with an XML, JSON, or format-specific parser.
   Do not scrape percentages from terminal decoration or use regular expressions
   as a substitute for a structured format.
6. Verify positive coverable line counts wherever the scope expects code, plus
   recognized source paths, expected modules, and expected raw reports, before
   generating a merged summary.
7. Confirm how the collector treats multiple decisions on one source line,
   partial line execution, compiler-generated branches, and condition versus
   decision coverage before interpreting line and branch rates together.
8. Preserve enough provenance in the result or CI log to reconstruct the scope
   manifest. A hosted dashboard is not the only copy of the evidence.

## Invalid evidence

Reject the result, even when it displays a plausible percentage, when any of
these conditions holds:

- tests, setup, or teardown for a declared expected host failed;
- an expected host, suite, module, or raw report is absent;
- no tests were discovered where tests were expected;
- coverable line counts are zero where the scope expects code, or branch counts
  are zero where the collector reports branches and the code has decisions;
- output predates the current run or may have survived a failed run;
- binaries, symbols, source paths, or report metadata point at another revision;
- the collector rejected an option or silently changed formats;
- a filter omitted suites that the claimed scope requires;
- an exclusion or module filter is malformed or unexpectedly broad;
- merged inputs disagree about source identity, metric semantics, or exclusions;
- report generation or upload failed and no verified local artifact remains; or
- only the final percentage is available, so the denominator cannot be audited.

Report the invalidity and the next discriminating check. Do not substitute an
older successful report or weaken the declared scope.

Recovery has two parts, and an answer about an invalid run should give both:

1. **Repair this run.** Withdraw or mark invalid any result already published,
   fix the cause, and rerun the full declared scope into a fresh output directory.
2. **Prevent a repeat.** Make upload and gating depend on a successful run and on
   every expected report being present, fresh, and from the current revision. A
   failed or incomplete run must block publication, not upload whatever file
   remains in the output directory.

## Merging reports

Merge reports to represent the union of tests over one logical source universe,
not to average percentages.

### Usually compatible

- Different test suites exercising the same instrumented binaries and source
  revision.
- Shards of one suite with identical collector settings.
- Separate processes whose reports use the same module identity and source-map
  conventions.
- Multiple environments that compile the same coverable locations, when the
  merge tool demonstrably deduplicates those locations.

### Requires proof or separate labels

- Different target frameworks, feature flags, conditional compilation, or code
  generators that change the coverable source universe.
- Different operating systems where platform-specific files or branches compile.
- Debug and optimized builds with different generated control flow or symbols.
- Reports from different collector products or versions.
- Reports with absolute paths rooted on different agents.
- Native and managed coverage with different metric semantics.

When compatibility is uncertain, keep reports separate and label each scope.
Separate truthful numbers are better than one uninterpretable aggregate.

## Exclusion scope changes

Adding or removing a module, path, attribute, or generated-source filter changes
the denominator and the meaning of the metric even when the tests do not change.
For example, excluding generated accessors can raise line coverage while covered
user-authored lines remain identical. Report that as a scope correction, not a
test improvement, and establish a new comparable baseline after validating the
new boundary.

## Denominator drift

For every before/after comparison, inspect more than the rate:

- covered and coverable lines;
- covered and coverable branches;
- module and source-file sets;
- exclusions and generated-source filters;
- test hosts and executed counts; and
- collector and report-generator versions.

A higher percentage accompanied by fewer coverable locations is a scope change
until proven otherwise. Classify it before crediting the improvement. Legitimate
causes include deleted dead code, generated-source corrections, and a deliberate
component boundary; each still needs an explicit explanation.

## Comparison result

Lead with one of these states:

- **Valid and comparable** - both runs satisfy one measurement contract.
- **Valid but differently scoped** - each result stands alone; no percentage
  delta is supported.
- **Invalid** - name the failed validity gate and the evidence needed to retry.

Only a valid and comparable pair supports a coverage increase or regression
claim.
