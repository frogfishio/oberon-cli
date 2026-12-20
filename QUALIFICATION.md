# CLI 0.1.0 qualification

**Technically accepted by Astra · 2026-12-20 UTC.** I checked the grammar and integer limits, verified exact argument locations in the real executable after correction and confirmed rollback and help generation. All six mutations and both wrong-answer controls reached the intended assertions. The integrated optimized process suite passed and the installed and restored consumers were byte-identical. [Accepted capsule and integration checks](evidence/stream/accepted/). Publication requires separate authorization.

The candidate provides a
bounded declarative argument parser and help generator with a separate process
adapter. It uses exact `@oberon/stdlib =1.0.0` and approved first-party MIT.
Publication requires separate authorization. The original [plan](evidence/archive/TODO.md)
and [baseline inventory](evidence/archive/inputs.sha256) are preserved. A text
scan found no third-party source notices; this is not a full provenance audit.

Terra runner authored the parser and synthetic client. Terra dist authored the
process consumer, argv vectors, automation and distribution. Astra independently
reviewed and ran these checks on Victus Linux x86-64, using published Oberon
1.0.0+build-371 executable SHA-256
`1ad0fb64d32d69ad56d1055f87935aae6462aa99c4d7b04912b751e0f1f65c1f`,
Bosun and Captain 1.0.1+build-1029 and Gritpack 1.2.91+build-1356. Debug and
optimized are two flag profiles on the same compiler. STRING requires an
allocating heap on this compiler; the `cli.probe2` E0301 result is retained
and no heap-free claim is made. Evidence is local and unsigned.

## Caller and behavior

The [installed consumer](examples/Main.ob) declares global verbose/quiet flags,
`serve` and `inspect`, a scoped bounded port and a hidden option. It generates
help from the same spec, sends parse errors to stderr and uses stdlib Process,
where `Argument(0)` is the first argument after the program name. No arguments
prints generated help and exits zero. [Process vectors](tests/process-check.sh)
check exact successful stdout and error index/offset/option, stdout/stderr
separation and exits for grouped and long forms, `--`, command scope, invalid
and duplicate values, missing, negative, empty and oversized tokens. They
include empty and UTF-8 positionals, hidden-value redaction, help visibility
and zero live heap records.

The [synthetic client](tests/src/Main.ob) also checks successful result survival
after source replacement, preservation after failure, exact-fit and one-byte
short help with guards, signed extremes, duplicate declarations and UTF-8.
Astra found that the process adapter initially replaced precise `TooMany`
coordinates; the runner corrected it, and final process vectors cover both an
overlong separate port value and overlong positional. The prior probes remain
in evidence.

## Mutation and replay

Clean self and process tests and restored self tests passed in debug and
optimized profiles. Three independent one-site mutations reached their intended
self-client assertions in both profiles, for six detections. A separate wrong
client expectation reached line 71 in both profiles; it is a runner control,
not mutation detection. [Results](evidence/stream/results.json), source diffs,
logs and gate records identify the executable and observation in each profile.
A build error is not detection.

| Fault | Intended assertion | Protected behavior |
|---|---:|---|
| missing-value | line 47 | A grouped short option requiring a missing value reports MissingValue |
| rollback | line 41 | A failed parse leaves the prior result intact |
| hidden | line 65 | Hidden option is excluded from generated help and exact size |

Run `bosun test compiler=ABS stdlib=ABS scratch=ABS suite=self profile=debug`
and `suite=process`, then `bosun mutate` with `fault=missing-value`, `rollback`,
`hidden` or `wrong`, followed by restored self. Repeat with `profile=optimized`,
a fresh scratch and one Victus gate unit per invocation. The README gives
staged installation commands.

## Local installation

The licensed capsule SHA-256 is
`891aecd6725fbb0bcf7e5014c2f1629159b240727d307f118b912f6e92612645`.
Astra ran clean install and cold frozen restore with the pinned stdlib through
a read-only local fixture: 19 and 16 steps passed, with one GET per package per
run. Package files, locks and executable bytes matched. Both installed examples
exited zero and reported zero live records, with executable SHA-256
`7ad458e5dabce08cae5b68ffaae58b4b182efd47454d184ceb96881988512735`.
The [consumer lock](evidence/stream/consumer.lock) SHA-256 is
`8dd66f38464daef6b7a40cf6ab2ff1d6484cf71c9753b6c85fef715ac5589f0c`.
The [input inventory](evidence/stream/inputs.sha256) covers source, tests,
examples, Bosun, manifest, README and license; evidence and this record are
excluded. The fixture does not establish public registry availability.

## Pattern disposition

Reuses [preflight and commit](../oberon-ecosystem/patterns/bytes.md#3-preflight-and-commit):
`Parse` builds a temporary result before publishing and `Help` verifies capacity
before writing. The [synthetic client](tests/src/Main.ob) preserves a prior
result after invalid input and verifies a short help buffer; the process caller
uses the same spec for parse and help. No new handbook entry is proposed.
