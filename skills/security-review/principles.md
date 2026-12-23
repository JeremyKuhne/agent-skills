# Severity and regression tests

Detail for the [security-review](SKILL.md) skill.

## Severity

Rate only what passes the finding bar. Severity reflects a reachable
consequence, not the category's worst case. Another reviewer's label does not
change the threat model.

- **High** - memory corruption, out-of-bounds access, type confusion, lifetime
  escape, code execution, unintended network access, secret disclosure,
  authorization bypass, or destruction of user data. Recommend fixing it in the
  same change.
- **Medium** - denial of service from hostile input, through CPU, memory, stack,
  or handle exhaustion; malformed hostile input
  accepted as valid or parsed ambiguously; a hang, opaque crash, or silently
  wrong result on plausible input. Usually worth fixing in the same change.
- **Low** - a reachable failure with a small, contained effect. Safe to defer.

A concern outside the threat model has no severity and needs no justification
for leaving it alone.

## Regression tests

Add tests only when the user asks for them or with an approved fix.

1. **Protect a property that could plausibly regress.** Good candidates are a
   fixed defect, a non-obvious algorithm chosen for its worst case, and a
   precondition that a refactor could break. Do not add a test per parameter,
   per category, or per safety claim.
2. **Never pin wrong output.** A test asserting "this silently truncates" locks
   the bug in. Add the corrected assertion with the fix.
3. **Test the shape, not one exploit.** "A declared count larger than the
   remaining bytes" lasts; the exact bytes from one advisory do not.
4. **Pair boundary tests for limits that exist:** one at the limit, one just
   over. Do not invent a limit so that it can be tested.
5. **Prefer deterministic evidence over elapsed time.** Count steps or compare
   growth across input sizes. A wall-clock assertion on a small margin is flaky;
   use a generous timeout only to stop a genuine hang.

Follow the repository's own conventions for test names and location.
