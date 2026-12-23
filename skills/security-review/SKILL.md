---
name: security-review
description: Evidence-based security review of a change. Classifies where each input comes from, then reports reachable defects with the cost of fixing them. Use when asked to "assess for security vulnerabilities", "do a security review", "check for ReDoS / DoS", or "audit untrusted input handling"; when a change handles input that crosses a trust boundary (network, privilege, or third-party content); or when it adds or alters `unsafe` code, native interop, or caller-validated APIs such as `Unsafe`, `MemoryMarshal`, and `Marshal`. Do not use merely because a member takes parameters or reads a local file.
license: MIT
compatibility: Requires read access to the change and its callers; validating an approved fix requires the repository's test runner.
metadata:
  portability: portable
  applicability: universal
  binding: optional-overlay
  risk: local-write
  maturity: canary
  requires: none
  related: pre-pr-self-review, performance-testing, fuzz-testing
---

# Security review

If `overlay.md` exists beside this file, read it before acting; it contains
repository-specific bindings. This core remains usable without it.

Find defects that someone can actually reach, and report what fixing them would
cost. The goal is a correct judgment, not more validation code. **No findings is
a valid and common result.**

## Review procedure

1. **Inventory.** Read the change. List the inputs it handles, the
   caller-validated APIs it uses, and the security claims it makes.
2. **Classify each input** as hostile, trusted, or unknown, and cite the
   evidence. Follow [threat-model.md](threat-model.md). Classify the input, not
   the repository: one product can read hostile messages and trusted settings.
3. **Look for failures** using the sections of [checklist.md](checklist.md) that
   match the code. For every new or altered use of `unsafe`, `Unsafe.*`,
   `MemoryMarshal.*`, `Marshal.*`, or native interop, also use
   [unsafe-apis.md](unsafe-apis.md).
4. **Test each candidate** against the finding bar below. Drop what fails it.
5. **Report and stop.** Use the format in [reporting.md](reporting.md). The
   review is read-only: do not change production code or add tests unless the
   user asked for that work or approves it after reading the report.

## The floor

Report these whatever the input's classification:

- memory corruption, out-of-bounds access, type confusion, or lifetime escape;
- unintended code or command execution, or unintended network access;
- crossing a privilege boundary, bypassing authorization, or disclosing secrets;
- destroying or overwriting data the user did not ask to change;
- a hang, opaque crash, or silently wrong result on **plausible** input: valid
  but very large, truncated, corrupt, or from another version.

Valid does not mean plausible. A failure that needs far more data, or far deeper
nesting, than that kind of data ordinarily has is plausible only if
documentation or a caller shows that real data reaches it. Without that evidence:

- hostile input: still a finding;
- unknown input: a question, not a finding;
- trusted input: leave it out.

If you cannot tell how large or deep that kind of data ordinarily is, ask, unless
the input is hostile.

This limit covers only how much valid data there is. Truncated data, corrupt
data, including a wrong declared length or count, and data from another version
are ordinary. Memory safety, code execution, privilege, data loss, and the
preconditions of caller-validated APIs never need evidence of size.

Denial of service that needs deliberately crafted input is not on the floor. It
is a finding only when the input is hostile.

## The finding bar

A finding needs all four:

1. **Path:** how the input reaches the code, with `file:line` evidence.
2. **Trigger:** a concrete input or state that causes the failure, plausible for
   that input's classification.
3. **Consequence:** what goes wrong, after accounting for checks already made by
   callers, the runtime, or the operating system.
4. **Cost:** what the fix does to legitimate use, including large inputs, hot
   paths, and compatibility.

The first three floor items are exceptions to the plausibility test: a crafted
trigger is enough whatever the classification, and for a public API, any call its
contract permits is a path. Data loss still needs a plausible trigger, but not
evidence of size.

For everything else, "a caller could pass" is not a path. If the trigger is
plausible only from an attacker and the input is trusted, the concern is outside
the threat model.

## Prefer structure over quotas

- **Structural checks** compare input with something real: a declared count with
  the bytes remaining, a sum with its integer type, an index with its buffer, a
  graph with its own cycles. Recommend these where a failure is reachable.
- **Quotas** are numbers someone chose: a maximum length, count, size, depth, or
  retained total. They reject valid input and are product decisions. Propose one
  only for hostile input that no structural check, better algorithm, or
  incremental read can handle. Never add one without the user's explicit choice.

Validate once, at the boundary where the input enters. Do not repeat a check in
internal helpers that callers already satisfy, or add defensive copies,
randomized comparers, or per-element checks for a trusted input.

## Related skills

Use the repository's performance-testing skill when the cost of a fix or a
worst-case input needs measurement, and its fuzz-testing skill when a parser of
hostile input needs exploration. A broader pre-PR self-review covers ordinary
correctness.

## Sub-pages

- [threat-model.md](threat-model.md) - how to classify an input, with or without
  a declared threat model.
- [checklist.md](checklist.md) - failure categories and when each applies.
- [unsafe-apis.md](unsafe-apis.md) - preconditions and failure modes of
  caller-validated APIs.
- [principles.md](principles.md) - severity and regression-test rules.
- [reporting.md](reporting.md) - report format and approval boundary.
