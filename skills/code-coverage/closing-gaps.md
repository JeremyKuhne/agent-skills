# Closing coverage gaps

Do not work through uncovered files in alphabetical order. Rank gaps by the
damage a plausible defect could cause and by how likely ordinary changes are to
disturb the behavior.

## Risk ranking

Review uncovered code in this order unless repository evidence changes it:

1. Changed production behavior in the current work.
2. Paths associated with prior defects or escaped regressions.
3. Public contracts, serialization formats, compatibility boundaries, and
   persistent state transitions.
4. Authentication, authorization, validation, parsing, unsafe memory access,
   resource ownership, and other security-sensitive behavior.
5. Decisions, error handling, cancellation, retries, cleanup, and concurrency.
6. Boundary values, empty and maximum inputs, and platform- or target-specific
   implementations.
7. Stable low-risk glue, forwarding members, and defensive paths.

Coverage does not supply this ordering. Use source, tests, issue history,
security review, and domain knowledge.

Material risk is a plausible defect that could reach a user, corrupt persistent
state, violate a public contract, expose or mishandle untrusted data, leak a
resource, or destabilize a critical algorithm. A forwarding member with no
decision or a defense for a proven impossible invariant is usually lower risk.

## Classify before acting

Assign each meaningful gap one disposition:

| Class | Action |
| --- | --- |
| Missing behavior test | Add a defect-sensitive test at the narrowest stable boundary. |
| Missing environment | Run the existing test on the platform, runtime, target, or configuration that owns the path. |
| Dead or obsolete code | Delete it and validate callers rather than writing a ceremonial test. |
| Generated or vendored code | Exclude by precise source boundary when the generator or upstream project owns testing. |
| Structurally unreachable defense | Verify the invariant, document why it is unreachable, and use the narrowest supported exclusion if policy requires one. |
| Collector or source-map artifact | Fix collection or mapping; do not change product tests to accommodate bad instrumentation. |
| Low-value reachable glue | Record the accepted risk when test cost and brittleness exceed the likely defect value. |

An uncovered exception path is not automatically unreachable. Trace its inputs
and callers before assigning that disposition.

When an expected environment or test host fails, rerun it or label the surviving
report as a narrower result. Do not silently remove that environment from the
measurement contract and claim an improvement.

## Design a meaningful test

A coverage-driven test should answer all of these questions:

- What externally visible outcome or invariant does it prove?
- What plausible defect would make the assertion fail?
- Which decision outcome, boundary, or state transition was previously absent?
- Is the test stable across harmless refactoring?
- Does it clean up resources and restore shared state on assertion failure?
- Does it run in every environment represented by the claimed coverage scope?

A plausible defect is a small mistake a reviewer could miss: changing `>` to
`>=`, omitting one decision outcome, using the wrong boundary value, returning
the wrong error, or failing to restore state on one path. Prefer assertions that
detect those changes over a test that fails only when the entire method body is
deleted or obviously reversed.

Prefer one focused scenario per distinct behavior. Exercise both sides of a
decision and values at, below, and above important boundaries. For failure paths,
assert the exception or error contract and any required post-failure state. For
stateful code, assert the transition and invariant, not only the return value.

Avoid tests whose only assertion is that execution completed, returned a
constant unrelated to the path, or matched a private implementation detail. A
test that executes a line but cannot detect a realistic fault raises coverage
without reducing meaningful risk.

## Iteration loop

1. Capture the valid baseline and the exact uncovered locations in scope.
2. Choose one risk-ranked behavior and state the expected coverage effect.
3. Add or refine the focused test.
4. Run that test first and confirm it reaches the intended behavior.
5. Recollect coverage under the same measurement contract.
6. Verify covered and coverable counts, not only the rate.
7. Run the broader suite required by the changed test infrastructure or product
   code.

If the gap remains, inspect inlining, source mapping, filters, and whether the
test actually selects the intended implementation before adding more tests.

## Exclusions

Every exclusion needs a narrow selector and one durable reason. Good candidates
include generated source tested at its generator, vendored code tested upstream,
and platform stubs that cannot execute in the report's explicitly narrower
environment. Prefer source-path or module filters for generated code when an
attribute would also hide user-authored members of a partial type.

Do not exclude difficult branches, exception handling, compatibility code, or
low-level unsafe code merely because reaching them is expensive. Those are often
the highest-risk gaps.

## Mutation-testing escalation

Execution coverage cannot show whether assertions detect incorrect behavior.
Use focused mutation testing when:

- line coverage is high but branch or assertion confidence is low;
- a small high-risk component claims complete coverage;
- a prior defect passed through already covered code;
- tests appear to assert implementation-neutral constants; or
- a threshold campaign adds many tests with little behavioral explanation.

Limit the mutation scope to the component or changed code first. Review
surviving mutants by behavior; equivalent or unreachable mutants need a
disposition, not a meaningless score chase. Mutation results complement line
and branch coverage and should not silently replace either repository policy.

## Stop condition

Stop adding tests for the coverage number when the remaining gaps are explicitly
classified, the material risks are covered or accepted, and further tests would
mostly assert compiler output, generated code, impossible states, or brittle
implementation details. Report the remaining uncovered locations and rationale;
do not imply that the suite is complete.

## Result summary

Report:

- the measurement scope and validity state;
- baseline and final covered/coverable line and branch counts;
- the behaviors and plausible defects pinned by new tests;
- deleted code, exclusions, or environment additions with rationale;
- important gaps deliberately left open; and
- whether focused mutation testing or another specialized workflow remains
  warranted.
