# @oberon/cli

`@oberon/cli` declares commands and typed options once, parses explicit or
process arguments, and generates matching help. It is MIT licensed, copyright
Alexander R. Croft, published by Frogfish LLC.

## Getting started

```sh
curl -fsSL https://get.gritpack.org/install/gritpack | sh
export PATH="$HOME/.frogfish/gritpack/bin:$PATH"
gritpack install oberon
mkdir cli-demo && cd cli-demo
gritpack init
gritpack add @oberon/cli '=0.1.0'
```

Pin `@oberon/cli = "=0.1.0"` and `@oberon/stdlib = "=1.0.0"`, then run
`gritpack verify`; restore a committed lock with `gritpack sync --frozen`.
Save this exact program as `src/Main.ob`:

```oberon
(* SPDX-FileCopyrightText: Copyright (C) Alexander R. Croft *)
(* SPDX-License-Identifier: MIT *)
MODULE Main;
IMPORT CLI, P := CLI.Process, Process, Text, IO, C := IO.Console, Bytes;

PROCEDURE main(): INTEGER;
VAR spec: CLI.SpecState; options: ARRAY 4 OF CLI.Option; commands: ARRAY 2 OF CLI.CommandSpec;
    parsed: CLI.ResultState; entries, working: ARRAY 4 OF CLI.Entry;
    positionals, workingPositionals, args: ARRAY 65 OF STRING; issue: CLI.Issue;
    help: ARRAY 4096 OF BYTE; part: Bytes.Range;
    cmd, argument, verbose, quiet: STRING;
    port, needed, sent, status, code, i, ignored: INTEGER;
BEGIN
  CLI.InitWith(spec);
  ASSERT(CLI.FlagWith(spec, options, "verbose", "v", "Show progress") = CLI.Ok);
  ASSERT(CLI.FlagWith(spec, options, "quiet", "q", "Suppress progress") = CLI.Ok);
  ASSERT(CLI.CommandWith(spec, commands, "serve", "Serve requests") = CLI.Ok);
  ASSERT(CLI.CommandWith(spec, commands, "inspect", "Inspect inputs") = CLI.Ok);
  ASSERT(CLI.ScopeWith(spec, commands, "serve") = CLI.Ok);
  ASSERT(CLI.IntegerWith(spec, options, "port", "p", 1, 65535, "Listen port") = CLI.Ok);
  ASSERT(CLI.IntegerWith(spec, options, "secret", "", 1, 9, "Private setting") = CLI.Ok);
  ASSERT(CLI.HideWith(spec, options, "secret") = CLI.Ok);
  ASSERT(CLI.ScopeWith(spec, commands, "") = CLI.Ok);
  IF Process.ArgumentCount() = 0 THEN status := CLI.HelpRequested
  ELSE status := P.ParseProcessWith(spec, options, commands, args, parsed, entries, working,
    positionals, workingPositionals, issue) END;
  code := 0;
  IF status = CLI.HelpRequested THEN
    needed := 0; status := CLI.HelpWith(spec, options, commands, "demo", help, needed);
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
    cmd := CLI.SelectedWith(parsed); verbose := "0"; quiet := "0";
    IF CLI.PresentWith(parsed, entries, "verbose") THEN verbose := "1" END;
    IF CLI.PresentWith(parsed, entries, "quiet") THEN quiet := "1" END;
    IF cmd = "serve" THEN
      port := 8080; IF ~CLI.GetIntWith(parsed, entries, "port", port) THEN port := 8080 END;
      ignored := C.PrintLine("command=" + cmd + " port=" + Text.FromInt(port) +
        " verbose=" + verbose + " quiet=" + quiet)
    ELSE
      ignored := C.PrintLine("command=" + cmd + " verbose=" + verbose + " quiet=" + quiet)
    END;
    IF ignored # IO.Ok THEN code := 2 END;
    i := 0;
    WHILE CLI.PositionalWith(parsed, positionals, i, argument) DO
      ignored := C.PrintLine("arg=" + argument);
      IF ignored # IO.Ok THEN code := 2 END; INC(i)
    END
  END;
  RETURN code
END main;
END Main.
```

Build with `oberon build . -O -o demo`, then run
`./demo serve -vq -p8080 -- -file`. Applications handle `CLI.HelpRequested`
themselves by checking their argument count.

With no arguments the program prints:

```text
Usage: demo <command> [options]
Commands:
  serve  Serve requests
  inspect  Inspect inputs
Options:
  --verbose (-v)  Show progress
  --quiet (-q)  Suppress progress
  --port (-p) <integer> [serve]  Listen port
  --help (-h)  Show help
```

## API

Legacy calls are `CLI.Init`, `CLI.Command`, `CLI.Scope`, `CLI.Flag`,
`CLI.Integer`, `CLI.Text`, `CLI.TextWithDash`, `CLI.Hide`, `CLI.Parse`,
`CLI.Present`, `CLI.GetInt`, `CLI.GetText`, `CLI.Positional`, `CLI.Selected`,
`CLI.ArgumentCount` and `CLI.Help`, using `CLI.Spec`, `CLI.Result`,
`CLI.MaxOptions`, `CLI.MaxCommands`, `CLI.MaxArgs` and `CLI.MaxScalar`.

Caller-sized calls are `CLI.InitWith`, `CLI.CommandWith`, `CLI.ScopeWith`,
`CLI.FlagWith`, `CLI.IntegerWith`, `CLI.TextWith`, `CLI.HideWith`,
`CLI.ParseWith`, `CLI.PresentWith`, `CLI.GetIntWith`, `CLI.GetTextWith`,
`CLI.PositionalWith`, `CLI.SelectedWith`, `CLI.ArgumentCountWith` and
`CLI.HelpWith`, with `CLI.SpecState`, `CLI.Option`, `CLI.CommandSpec`,
`CLI.ResultState` and `CLI.Entry`. `ParseWith` needs distinct published and
working arrays and preserves the published result on refusal. Process callers
use `CLI.Process.ParseProcess` or `CLI.Process.ParseProcessWith`.

For incremental input, allocate a `CLI.Scanner`, working `CLI.Entry` and
positional arrays, and a parallel INTEGER array for original argument indices.
`CLI.BeginWith` initializes the scan; its final boolean requests options before
operands. Feed each argument once with `CLI.FeedWith`. After each successful
feed, `scan.option` is the completed option's declaration index or -1 and
`scan.operand` is the new positional index or -1. Inspect `scan.result` and
working entries to validate a completed value before feeding another argument.
`CLI.FinishWith` checks for a missing value and commits into distinct output
arrays only on success. A refusal leaves the published result unchanged.
`CLI.PositionalCountWith` returns the positional count and
`CLI.PositionalIndexWith` reads the zero-based original index from the committed
index array. Help returns `HelpRequested` with its index in `Issue`. Each
array's length is the caller's storage budget; no argument vector is retained.
The declaration and working arrays must remain unchanged except through these
calls for the duration of a scan. Grouped short flags may complete together;
`scan.option` identifies the last one completed by a feed.

Equals text accepts empty and dash-leading values; separate dash-leading text
is opt-in. Grouped flags, attached short integers and `--` are supported.
Statuses are `CLI.Ok`, `CLI.HelpRequested`, `CLI.InvalidSpec`, `CLI.InvalidArgs`,
`CLI.UnknownOption`, `CLI.MissingValue`, `CLI.InvalidValue`, `CLI.Duplicate`,
`CLI.UnknownCommand`, `CLI.NoSpace` and `CLI.TooMany`. Expected kinds are
`CLI.FlagExpected`, `CLI.IntegerExpected` and `CLI.TextExpected`. Core
caller-sized parsing has no scalar limit; see [LIMITS.md](LIMITS.md).

## Running the tests

```sh
git clone https://github.com/frogfishio/oberon-cli
cd oberon-cli
gritpack sync
oberon run --member tests
```

## Learn more

Learn about Oberon at [oberonlang.org](https://oberonlang.org).
