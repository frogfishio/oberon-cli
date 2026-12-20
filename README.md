# @oberon/cli

`@oberon/cli` declares commands and options once for parsing and generated
help. The parser accepts synthetic argument arrays; `CLI.Process` obtains
process arguments separately. The package is MIT licensed and depends on
`@oberon/stdlib` exactly `=1.0.0`.

## Consumer example

For a package available on the public registry, create `gritpack.toml` in an
empty directory:

```toml
[package]
name = "@oberon/cli-demo"
version = "0.1.0"
dialect = "oberon/07z"
encoding = "source/utf8"
files = ["src/**"]

[dependencies]
"@oberon/stdlib" = "=1.0.0"
```

The manifest directly pins stdlib because the example imports its process,
text and console modules. Run `gritpack add @oberon/cli '=0.1.0'` and
`gritpack verify`. Save this as `src/Main.ob`:

```oberon
MODULE Main;
IMPORT CLI, P := CLI.Process, Process, Text, IO, C := IO.Console, Bytes;

PROCEDURE main(): INTEGER;
VAR spec: CLI.Spec; parsed: CLI.Result; issue: CLI.Issue;
    help: ARRAY 4096 OF BYTE; part: Bytes.Range;
    cmd, argument, verbose, quiet: STRING;
    port, needed, sent, status, code, i, ignored: INTEGER;
BEGIN
  CLI.Init(spec);
  ASSERT(CLI.Flag(spec, "verbose", "v", "Show progress") = CLI.Ok);
  ASSERT(CLI.Flag(spec, "quiet", "q", "Suppress progress") = CLI.Ok);
  ASSERT(CLI.Command(spec, "serve", "Serve requests") = CLI.Ok);
  ASSERT(CLI.Command(spec, "inspect", "Inspect inputs") = CLI.Ok);
  ASSERT(CLI.Scope(spec, "serve") = CLI.Ok);
  ASSERT(CLI.Integer(spec, "port", "p", 1, 65535, "Listen port") = CLI.Ok);
  ASSERT(CLI.Integer(spec, "secret", "", 1, 9, "Private setting") = CLI.Ok);
  ASSERT(CLI.Hide(spec, "secret") = CLI.Ok);
  ASSERT(CLI.Scope(spec, "") = CLI.Ok);
  IF Process.ArgumentCount() = 0 THEN status := CLI.HelpRequested
  ELSE status := P.ParseProcess(spec, parsed, issue) END;
  code := 0;
  IF status = CLI.HelpRequested THEN
    needed := 0; status := CLI.Help(spec, "demo", help, needed);
    IF status = CLI.Ok THEN
      part.start := 0; part.count := needed;
      status := C.WriteAllRange(C.Stdout, help, part, sent)
    END;
    IF status # IO.Ok THEN code := 2 END
  ELSIF status # CLI.Ok THEN
    ignored := C.ErrorLine("error argument=" + Text.FromInt(issue.index) +
      " offset=" + Text.FromInt(issue.offset) + " option=" + issue.option);
    code := 2
  ELSE
    cmd := CLI.Selected(parsed); verbose := "0"; quiet := "0";
    IF CLI.Present(parsed, "verbose") THEN verbose := "1" END;
    IF CLI.Present(parsed, "quiet") THEN quiet := "1" END;
    IF cmd = "serve" THEN
      port := 8080; IF ~CLI.GetInt(parsed, "port", port) THEN port := 8080 END;
      ignored := C.PrintLine("command=" + cmd + " port=" + Text.FromInt(port) +
        " verbose=" + verbose + " quiet=" + quiet)
    ELSE
      ignored := C.PrintLine("command=" + cmd + " verbose=" + verbose + " quiet=" + quiet)
    END;
    IF ignored # IO.Ok THEN code := 2 END;
    i := 0;
    WHILE CLI.Positional(parsed, i, argument) DO
      ignored := C.PrintLine("arg=" + argument);
      IF ignored # IO.Ok THEN code := 2 END; INC(i)
    END
  END;
  RETURN code
END main;
END Main.
```

Build with `oberon build . -O --heap-stats -o demo`. For example,
`./demo serve -vq -p8080 -- -file` parses grouped flags and a short attached
integer value, then treats `-file` as positional. `./demo --help` prints help
from the same specification. With no arguments the example displays help.
The published compiler requires an allocating heap for managed strings. Keep
the consumer lock, restore with `gritpack sync --frozen`, and verify again.

For a separately staged local hub, append `--hub "$hub" --ca "$ca"` to both
`gritpack add` and `gritpack sync --frozen`; the hub must serve CLI and the
pinned stdlib. Local fixture results do not establish public availability.

## Parsing and ownership

Initialize one `Spec`, add commands and options, and select command scope with
`Scope`; an empty scope selects global options. `Flag` and `Integer` add typed
options. `Hide` excludes an option from help without disabling it. Names and
short keys must be unique, and `help`/`h` are reserved. The parser supports
long options with separate or `=` values, grouped short flags, an attached
short integer and `--` to end option parsing. Options do not use prefix
matching. Duplicate scalar options and out-of-range integers are errors.

`CLI.Parse` takes explicit strings and count; `CLI.Process.ParseProcess` uses
stdlib `Process.Argument(0)` for the first argument after the program name.
On success it publishes a `Result` containing managed strings independent of
the source array. On refusal the previous result is unchanged; `Issue` gives
status, zero-based argument index and Unicode scalar offset, option, command
and expected kind where applicable. Hidden option values are not retained in
`Issue`. Check `HelpRequested` separately and call `Help` with the same spec.
`Help` writes UTF-8 into caller storage and reports required capacity; a short
buffer is not modified.

The current limits are 32 options, 8 commands, 64 arguments and 256 scalars
per bounded string. Help uses bounded temporary output; the caller supplies
its destination. Reuse one result only after each call completes; the package
does not retain references to the caller's argument array.

## Checking a source checkout

Use Bosun and Captain 1.0.1+build-1029, Gritpack 1.2.91+build-1356,
Oberon 1.0.0+build-371 and the verified published stdlib 1.0.0 on Linux
x86-64. The compiler SHA-256 is
`1ad0fb64d32d69ad56d1055f87935aae6462aa99c4d7b04912b751e0f1f65c1f`.
Set `compiler` and `stdlib` to absolute paths; use a fresh absolute scratch
directory and one Victus gate unit for each command.

```sh
bosun list --json
bosun check
bosun test compiler="$compiler" stdlib="$stdlib" scratch="$(mktemp -d)" suite=self profile=debug
bosun test compiler="$compiler" stdlib="$stdlib" scratch="$(mktemp -d)" suite=process profile=debug
bosun mutate compiler="$compiler" stdlib="$stdlib" scratch="$(mktemp -d)" profile=debug fault=missing-value
```

Run `debug` and `optimized` with an allocating heap and statistics. The self
client checks synthetic arrays; the process client checks exact standard
output, diagnostics, exit status, argument numbering, scope and redaction.
Mutations `missing-value`, `rollback` and `hidden` must trigger their intended
self-client assertions. `wrong` changes a client expectation and is a runner
control, not a product mutation. Run each between clean and restored tests.
A build failure is not detection. The installed stdlib source is verified
before copying.

### Staged installation check

Run `bosun check` to produce `.bosun/cli.capsule`. With a read-only loopback
hub serving CLI and the pinned stdlib, an absolute CA path and compiler path,
and an existing fresh absolute scratch directory, run each as a separate
Victus gate unit with the same arguments:

```sh
bosun install compiler="$compiler" scratch="$scratch" hub="$hub" ca="$ca" path="$PATH"
bosun restore compiler="$compiler" scratch="$scratch" hub="$hub" ca="$ca" path="$PATH"
```

Install creates a consumer; restore copies its lock into a separate fresh
consumer with empty caches. Both compare the capsule with the lock and
installed files, then run the README example with heap statistics and require
zero live records. The local hub is prepared separately; neither task publishes.
