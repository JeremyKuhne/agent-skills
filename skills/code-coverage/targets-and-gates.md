# Targets and gates

Coverage gates prevent untested behavior from accumulating; they do not certify
software quality. Choose each gate for a named risk and a measured denominator.

## Metric roles

| Metric | Useful question | Important limitation |
| --- | --- | --- |
| Project line coverage | Did the established codebase lose exercised lines? | Large denominators can hide untested changes. |
| Patch coverage | Are changed coverable lines exercised? | Executed lines may have weak assertions; tiny patches are volatile. |
| Branch coverage | Were independent decision outcomes exercised? | Compiler-generated branches and collector semantics can add noise. |
| Method or function coverage | Which entry points were never entered? | Entering a method says little about paths or outcomes. |
| Component coverage | Is a high-risk subsystem meeting its own policy? | Selective boundaries can be used to hide weaker neighboring code. |

Report covered and coverable counts with each percentage. Do not compare line
coverage to branch coverage or silently switch metrics between baseline and
candidate.

## Establish a baseline

Before making a new gate blocking:

1. Run the complete measurement contract on the default branch or its exact
   merge candidate.
2. Repeat representative runs when the suite, generated source, platform, or
   collector may vary. Record percentage and denominator movement separately.
3. Investigate missing reports, source-map instability, and unexplained
   denominator changes before choosing a tolerance.
4. Publish the scope and exclusions next to the policy.
5. Start informationally when the pipeline or baseline is new, then make the
   status blocking after it has demonstrated stable behavior.

Do not choose a tolerance before measuring variance. Use the smallest tolerance
that accounts for demonstrated collector, rounding, or environment movement. A
tolerance is not a recurring budget for untested changes.

## Default policy shape

For an established repository, prefer both:

- a **project ratchet** based on the valid base revision, with only measured
  tolerance; and
- a **changed-code gate** that applies a stronger expectation to new or modified
  coverable lines.

When no local policy or evidence exists, 80% changed-line coverage is a
reasonable provisional starting point for discussion, not a universal optimum.
Published guidance from Google calls 90% a good lower threshold for each commit;
prefer a higher bar when the repository's changed code already meets it.
Do not turn it into a blocking gate, or apply one number across components,
without a stable baseline for each component and a reviewed decision. Review the
specific uncovered changed lines during code review. Raise or lower the number
only after examining risk, assertion quality, suite cost, baseline stability,
and the kinds of lines the gate accepts or rejects.

Do not let the provisional percentage automatically pass high-risk uncovered
lines. Security boundaries, parsers, persistent state, resource ownership, and
complex state machines need explicit behavior and branch dispositions even when
the patch rate exceeds 80%; ordinary low-risk glue may justify a lower rate when
the exact uncovered lines are reviewed.

"Add a test" is not a complete disposition for a high-risk line. For each one,
name the triggering input or state and the outcome the test must assert: for
example, the specific error for malformed input, or that a rejected request is
denied and leaves no partial state or held resource. If the line stays
uncovered, name who accepts the risk and why.

Do not impose an arbitrary high project floor on a legacy codebase. Preserve its
baseline, cover changed behavior, and set reachable improvement milestones. The
60%, 75%, and 90% bands in the research ledger are orientation points for
discussion, not pass/fail standards.

## Policy by repository state

| State | Practical first policy |
| --- | --- |
| Existing healthy project | Base-relative project ratchet plus changed-code gate; tolerance only for observed variance. |
| Legacy project with low coverage | No sudden high project floor; prevent regression, cover changed behavior, and schedule risk-ranked milestones. |
| Greenfield project | Report lines and branches; begin with a changed-code gate, then set a project floor after stable complete runs. |
| Mature project near 90% | Inspect remaining gaps and escaped defects before pursuing 95% or 100%. |
| Small high-risk component | Explicit behavior and branch matrix; consider focused mutation testing in addition to coverage. |

## Patch-gate edge cases

- A tiny patch can move in large percentage steps. Inspect exact uncovered lines
  before waiving or failing it.
- Deleted lines and non-coverable declarations can make the patch denominator
  differ from textual diff size.
- Partial line execution and compiler-generated sequence points vary by tool.
- Changes to tests alone may produce no coverable patch lines; the status should
  be neutral rather than manufactured from project coverage.
- A changed line may be safely unreachable or platform-specific. Record that
  disposition; do not add an assertion-free test merely to execute it.

Use a documented waiver for a specific line or change when necessary. Do not
lower the repository-wide target to accommodate one justified exception.

## Branch and component gates

Add a branch gate only after verifying the collector's branch semantics and
baseline stability. Start by reporting branch gaps in changed or high-risk code;
make it blocking when the signal is actionable and generated-control-flow noise
is controlled.

Use component gates when ownership, risk, or testability materially differs,
such as a parser, authorization boundary, or compatibility layer. Define the
component by stable source paths or modules, publish every component status, and
retain a project-level view so uncovered code cannot disappear between scopes.

## Raising a target

Raise a gate when valid history shows the new floor is already sustainable and
the change will catch meaningful regressions. Ratchet in small, reviewable steps;
do not require a cleanup campaign merely to change a round number.

## Lowering or widening tolerance

Require evidence of one of these conditions:

- the previous denominator was wrong;
- stable generated or platform variance exceeds the configured tolerance;
- a source reorganization changed metric semantics;
- a justified scope correction added coverable code; or
- the gate blocks changes without identifying actionable test risk.

State the old and new scope, counts, reason, and follow-up. A difficult-to-test
feature or a failing pull request is not enough by itself.

## Anti-gaming review

Block a proposed policy or fix that achieves compliance by:

- adding broad exclusions for ordinary production code;
- including test assemblies in the numerator without a stated reason;
- dropping a suite, platform, target, or module from the declared scope;
- asserting constants or implementation trivia only to mark lines covered;
- splitting code into non-coverable shapes;
- lowering a threshold without baseline evidence; or
- reporting only the percentage while hiding coverable counts.

The gate is useful only while its denominator and tests retain meaning.
