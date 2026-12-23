# Reporting

Detail for the [security-review](SKILL.md) skill.

## Format

Lead with the verdict. Leave out empty sections, and do not list categories that
turned up nothing.

```text
<No findings. | N findings: highest severity first.>

Inputs reviewed
- <input>: hostile / trusted / unknown (<evidence or declared source>)

Finding 1: <one-line summary>
Severity: High / Medium / Low
Path and trigger: <file:line evidence and the concrete failing input>
Consequence: <what goes wrong>

Options
- No change: <what stays exposed, and to whom>
- <approach>: <change, and its cost to legitimate use>

Recommendation: <one option and why>

Questions
- <an unknown input or unverified path, and how the answer changes the result>

Outside the threat model
- <concern>: <one line on why it does not apply>
```

- Always include **No change**, and recommend it when the fix costs more than
  the failure.
- Say so when an option adds a quota, rejects input accepted today, changes a
  public API, or adds work to a hot path.
- List a concern outside the threat model only if a reader would otherwise
  wonder about it. One line each.
- If you could not verify a finding's path or trigger, present it as a question.

## Approval boundary

After the report, **end your turn**. Change production code only for a fix the
user has already requested or approves in reply.

- Approval covers the named finding and option. It does not extend to other
  findings, similar code elsewhere, or extra validation noticed along the way.
- Keep an approved fix to the smallest change that removes the failure, with a
  focused regression test where [principles.md](principles.md) calls for one.
- Run the relevant tests on every supported target whose behavior could differ.
- If the fix turns out to need a quota or a broader change, stop and ask again.
