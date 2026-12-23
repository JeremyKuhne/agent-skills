# Failure categories

Detail for the [security-review](SKILL.md) skill. Use only the sections that
match the code. These are prompts for finding reachable failures, not
requirements to satisfy: a "no" is not a finding until it passes the finding bar
in [SKILL.md](SKILL.md).

| Section | Applies when |
| --- | --- |
| 1. Declared lengths and sizes | Input states how much data follows |
| 2. Integer overflow | Lengths, counts, or offsets are combined or narrowed |
| 3. Allocation | A declared size, expansion, or retained data determines how much is allocated |
| 4. Algorithmic complexity | Matching, backtracking, nested scans, or recursion over input |
| 5. Malformed structure | The change parses or decodes a format |
| 6. In-band sentinels | An encoder reserves values that data could contain |
| 7. Caller-validated APIs | Always, for `unsafe` code and native interop |
| 8. Paths | A root must contain a path, or resolution affects what is written |
| 9. Argument validation | A new public contract |

## 1. Declared lengths and sizes

- Is a declared length or count checked against the bytes remaining before it
  drives an allocation, a seek, or a loop?
- When the remaining length is unknown, is the data read incrementally instead
  of trusting the declared size?

Size alone is not a defect. The absence of a maximum length is not a finding
for trusted or unknown input. For hostile input, first look for a structural
check or streaming design; see "Prefer structure over quotas" in
[SKILL.md](SKILL.md). Respect limits that the caller or format already defines.

## 2. Integer overflow

- Can a sum or product (`a.Length + b.Length`, `count * elementSize`) exceed its
  type for an input the code can really receive? Use `checked` or a wider type.
- Is a running length narrowed (`(char)length`, `(byte)count`) before it is
  checked? Truncation can make later data decode as structure.

Large legitimate inputs reach these limits too, so this often applies to trusted
input. Prefer widening over rejecting the input.

## 3. Allocation

- Can a small input cause a much larger allocation, through a declared size,
  expansion, or decompression?
- Does memory grow faster than the input for ordinary large data?

Allocating in proportion to input the caller already holds is normal.

## 4. Algorithmic complexity

- Does a plausible large input take so long that it amounts to a hang? That is a
  finding for any classification. Merely being slower than ideal is performance
  work, not a security finding.
- Does only a crafted input do that? That is a finding for hostile input.
- For wildcard matching, a fixed set of savepoints that later wildcards
  overwrite avoids exponential retries. Prefer a better algorithm to a length
  cap.
- Does recursion follow nesting in the input? Exhausting the stack terminates a
  .NET process and cannot be caught. Nesting that is plausible, as
  [SKILL.md](SKILL.md) defines it, is a finding for any classification.
  Otherwise it is a finding for hostile input, a question for unknown input, and
  nothing for trusted input. Prefer an iterative algorithm to a depth limit.
- Hash-collision attacks matter only when hostile keys meet a deterministic
  hash.

## 5. Malformed structure

- Does truncated or corrupt input end in a clear, defined error rather than a
  hang, an unrelated exception, or a plausible wrong answer?
- Can malformed hostile input be accepted as something else?

Check what the underlying parser, runtime, or operating system already rejects.
Do not duplicate it.

## 6. In-band sentinels

If an encoder reserves values such as opcodes, length prefixes, or control
characters, can ordinary data contain them, and is that data still
distinguishable from structure?

## 7. Caller-validated APIs

Review every new or altered use against [unsafe-apis.md](unsafe-apis.md). The
compiler does not check these preconditions, so classification does not excuse
them.

## 8. Paths

Containment applies only where the product promises that results stay under a
root, or hostile input supplies part of a path. A trusted operator choosing their
own path is not traversal.

Where it applies:

- `Path.Combine` discards the trusted prefix when a later argument is rooted;
  use `Path.Join`.
- `Path.IsPathRooted` is also true for Windows drive-relative and root-relative
  paths; use `Path.IsPathFullyQualified` when independence from the current
  directory matters.
- Resolve relative paths with `Path.GetFullPath(path, knownFullyQualifiedBase)`,
  then check containment. Deterministic resolution is not containment.
- Decide and document whether symbolic links are followed.

For any input, check that a plausible path mistake cannot overwrite the source
data or another file the user did not name.

## 9. Argument validation

New public members should reject arguments their contract forbids, following the
repository's conventions. This is ordinary API quality: raise it here only when
the missing check leads to a consequence on the floor. Internal members rely on
the boundary that validated the data, except for the preconditions in section 7.
