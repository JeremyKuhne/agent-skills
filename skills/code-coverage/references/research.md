# Code coverage research ledger

This page records the evidence behind the skill's operational rules and numeric
orientation points. Coverage tooling changes quickly, while the interpretation
warnings are durable. Recheck version-specific commands before changing a
collector or CI integration.

Sources were reviewed on 2026-09-08.

## Authority and use

| Source type | Use in this skill |
| --- | --- |
| Official test-platform documentation | Collector capabilities, formats, settings, and exit behavior |
| Official testing guidance | Limits of coverage as a quality measure and unit-test characteristics |
| Coverage-service documentation | Exact project and patch status semantics |
| Experienced practitioner guidance | Interpretation heuristics and warnings against percentage targets |
| Mutation-tool documentation | What mutation testing does; not an independent quality threshold |

No source establishes one universally correct coverage percentage. Numeric
recommendations below are orientation points or provisional policy defaults,
not empirical guarantees of defect prevention.

## Microsoft: unit testing best practices

Source: [Unit testing best practices for .NET](https://learn.microsoft.com/dotnet/core/testing/unit-testing-best-practices)

Supported conclusions:

- High coverage does not establish high code quality.
- An overly ambitious goal can be counterproductive.
- Moving a complex project from 90% to 95% may require disproportionate effort
  for the remaining edge cases.
- Tests should be fast, isolated, repeatable, self-checking, and timely.

Limitations: the page gives no recommended universal threshold and discusses
unit tests rather than every integration or system-test coverage topology.

## Microsoft: code coverage for unit testing

Source: [Use code coverage for unit testing](https://learn.microsoft.com/dotnet/core/testing/unit-testing-code-coverage)

Supported conclusions:

- Coverage can describe lines, branches, or methods.
- Data collectors and report generators are separate responsibilities.
- Cobertura is a portable machine-readable format supported by common .NET
  collector paths.
- Human-readable report generation is a separate post-processing step.

Limitations: examples use particular .NET tools and a small sample. They explain
mechanics, not realistic organizational targets.

## Microsoft: Microsoft.Testing.Platform coverage

Source: [Code coverage with Microsoft.Testing.Platform](https://learn.microsoft.com/dotnet/core/testing/microsoft-testing-platform-code-coverage)

Supported conclusions:

- The Microsoft coverage extension supports binary, XML, and Cobertura output
  plus an XML settings file.
- MTP test applications need the appropriate coverage extension available.
- Test assemblies are excluded by default in the MTP extension, unlike older
  VSTest defaults.
- MTP's first-class coverage result and threshold model is available starting
  with MTP 2.4, and a threshold failure can use a distinct process exit code.
- Coverlet also has an MTP integration with its own options and formats.

Limitations: package compatibility, feature availability, command syntax, and
exit codes are version-sensitive. Inspect the repository's installed versions and
test host help rather than copying commands blindly.

## Google Testing Blog

Source: [Code Coverage Best Practices](https://testing.googleblog.com/2020/08/code-coverage-best-practices.html)

Supported conclusions:

- Coverage is a lossy, indirect metric and should not be the only source of
  truth.
- Google describes 60% as acceptable, 75% as commendable, and 90% as exemplary,
  while rejecting broad top-down mandates.
- Teams should select values that fit business needs, improve low coverage, and
  ensure new code meets the selected standard.
- Moving from 30% to 70% is generally more valuable than obsessing over 90% to
  95%.
- For changed code specifically, Google calls per-commit goals of 99% reasonable
  and 90% a good lower threshold.
- Human review of uncovered lines and behaviors is more useful than
  over-indexing on one target number.

Limitations: these are experienced internal-practice heuristics from 2020, not
controlled evidence that the bands predict defects in every domain. The skill
uses them only as orientation points.

## Martin Fowler

Source: [Test Coverage](https://martinfowler.com/bliki/TestCoverage.html)

Supported conclusions:

- Coverage is useful for finding untested code and weak spots.
- A numeric level says little about whether tests are good.
- Low coverage, particularly below roughly half, is a warning sign; thoughtful
  testing often produces upper-80s or 90s coverage without making the number the
  goal.
- Universal 100% targets are suspicious because weak tests can satisfy them.

Limitations: this is practitioner judgment from 2012, not a current tool
specification or statistical threshold study.

## Codecov status semantics

Source: [Codecov status checks](https://docs.codecov.com/docs/commit-status)

Supported conclusions:

- A project status measures overall project coverage and can compare against
  the base commit automatically.
- A threshold permits a configured drop while retaining a passing status.
- A patch status measures lines adjusted in the pull request or commit rather
  than the whole project.
- Component paths and upload flags can produce separately scoped statuses.

Limitations: these are Codecov product semantics, not general definitions for
all coverage services. Configuration defaults and field behavior can change.

## Stryker.NET

Source: [Stryker.NET introduction](https://stryker-mutator.io/docs/stryker-net/introduction/)

Supported conclusion: mutation testing temporarily injects faults to test
whether the suite detects them. This directly probes a limitation that execution
coverage cannot answer.

Limitations: the page documents one tool and supplies no universal mutation-score
target. The skill therefore uses mutation testing as a focused escalation, not a
default gate.

## Derived policy choices

These are reasoned defaults built from the sources, not claims made verbatim by
any one source:

- Prefer a base-relative project ratchet plus a stronger changed-code gate.
- Use 80% changed-line coverage only as a provisional starting point when local
  policy and evidence are absent. This is deliberately below Google's 90%
  per-commit lower threshold, because a repository without a baseline has not
  shown that a stricter gate would be stable. Raise it as evidence allows.
- Establish the project floor from repeated valid repository measurements rather
  than a universal number.
- Apply tolerance only to measured report variance and rounding behavior.
- Inspect branch coverage and assertion quality before pursuing very high line
  coverage.
- Escalate to focused mutation testing for small high-risk components or
  suspiciously easy complete coverage.
