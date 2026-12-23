# Classifying input

Detail for the [security-review](SKILL.md) skill. Decide who controls an input
before deciding whether a failure matters.

## Use a declared model first

Take the first source that answers the question:

1. The user's request. "Assume the file is malicious" or "check this for ReDoS"
   makes the named input hostile for this task only. A plain request for a
   security review does not change any classification.
2. `overlay.md`.
3. The repository's security policy, specification, or API documentation.

If two of these conflict, follow the earlier one and mention the conflict. If
none covers an input, trace it.

## Trace undeclared input

Follow each input the change handles back to its source, and stop at the first
conclusive evidence. Ask:

> In a supported workflow, can someone other than the person running this code,
> or someone with less privilege than the process, control these bytes?

| Evidence | Classification |
| --- | --- |
| Received from a socket, HTTP endpoint, or network-reachable pipe | Hostile |
| Fetched content that third parties write: feeds, messages, downloads, packages | Hostile, even in a local desktop app |
| An elevated process or service reads a file, pipe, or registry key that less privileged users can write | Hostile; this is a privilege boundary |
| CI processes a fork's pull request with secrets or a write token | Hostile |
| Opening files received from other people is a normal, supported use of the product | Hostile |
| Command-line arguments, the user's own settings, the repository's own files, or output of the product's own tools | Trusted |
| A general-purpose library parameter with no caller in view | Unknown |

These are **not** evidence of hostile input:

- the member is `public`, or its data crosses an API boundary;
- the input is a file, a string, or a parser's argument;
- someone *could* obtain the file from elsewhere, though that is not a supported
  use;
- an earlier comment or reviewer called it "untrusted" without naming a source.

Cite the source for a hostile classification, for example "hostile: article body
read from the news server at `Client.cs:88`". Without a citation, do not call the
input hostile: it is trusted if the evidence shows that, and otherwise unknown.

## What each classification means

- **Hostile:** assume deliberately crafted input. Denial of service, ambiguous
  parsing, and containment escapes are in scope along with the floor.
- **Trusted:** assume good intent, not perfect data. Input can be huge,
  truncated, corrupt, from another version, or simply a mistake. Only the floor
  applies.
- **Unknown:** the floor applies. For anything else, check what the
  documentation promises. If it is silent, raise the concern **once**, as a
  question or a caller responsibility. Do not treat it as a defect or add a
  limit.

  Example: a library method returns an `int` count of the words in a text. No
  caller or documentation suggests billions of words, and ordinary text has far
  fewer. "A long enough valid text overflows it" is true, but is not evidence
  that real text is that long. The only effect is a wrong count, so report no
  finding and ask how large the texts can be.

State any classification you inferred in the report, so the user can correct it.
When an answer would help later reviews, offer to record it in the repository's
overlay; do not edit the overlay unasked.
