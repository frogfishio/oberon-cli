# @oberon/cli

Reads options such as `--port 8080` and lists of files, and writes the text for `--help`. You describe once what your program
accepts; the same description serves for both.

```oberon
MODULE Main;
(* greet [--loud] [--times N] [--word TEXT] NAME... *)
IMPORT CLI, CLI.Process, IO, IO.Console;

PROCEDURE main(): INTEGER;
VAR spec: CLI.Spec; given: CLI.Result; wrong: CLI.Issue; name, word, ending: STRING; status, times, i, k, code: INTEGER;
BEGIN
  CLI.Init(spec);
  ASSERT(CLI.Flag(spec, "loud", "l", "End with an exclamation mark") = CLI.Ok);
  ASSERT(CLI.Integer(spec, "times", "t", 1, 10, "How often to greet") = CLI.Ok);
  ASSERT(CLI.Text(spec, "word", "w", "The greeting, or else Hello") = CLI.Ok);
  ASSERT(CLI.Argument(spec, "name", CLI.OneOrMore, "Who to greet") = CLI.Ok);

  status := Process.ParseProcess(spec, given, wrong); code := 0;
  IF status = CLI.HelpRequested THEN
    ASSERT(Console.Print(CLI.HelpText(spec, "greet")) = IO.Ok)
  ELSIF status # CLI.Ok THEN
    ASSERT(Console.ErrorLine("greet: " + CLI.Explain(wrong) + "; try --help") = IO.Ok); code := 2
  ELSE
    IF ~CLI.GetInt(given, "times", times) THEN times := 1 END;
    IF ~CLI.GetText(given, "word", word) THEN word := "Hello" END;
    IF CLI.Present(given, "loud") THEN ending := "!" END;
    i := 0;
    WHILE CLI.Positional(given, i, name) DO
      FOR k := 1 TO times DO ASSERT(Console.PrintLine(word + " " + name + ending) = IO.Ok) END;
      INC(i)
    END
  END
RETURN code
END main;
END Main.
```

`oberon run -- -lt2 Ada` prints `Hello Ada!` twice, and `oberon run -- --word=Hi Ada` prints `Hi Ada`. With `-t 11` it prints on standard
error:

```text
greet: the option --times needs a whole number from 1 to 10; try --help
```

Without a name it prints `greet: the argument NAME is missing; try --help`. `oberon run -- --help` prints:

```text
Usage: greet [options] NAME...
Arguments:
  NAME...  Who to greet
Options:
  --loud (-l)  End with an exclamation mark
  --times (-t) <integer>  How often to greet
  --word (-w) <text>  The greeting, or else Hello
  --help (-h)  Show help
```

A program with commands, such as `demo serve --port 80`, is in [examples/Main.ob](examples/Main.ob).

## Install

The commands below use a Unix shell. Gritpack shows you the [Oberon](https://oberonlang.org) compiler licence and asks you to accept it.

```sh
curl -fsSL https://get.gritpack.org/install/gritpack | sh
export PATH="$HOME/.frogfish/gritpack/bin:$PATH"
gritpack install oberon
oberon new demo
cd demo
gritpack add @oberon/cli 1.0.0
gritpack add @oberon/stdlib 1.0.0
```

Then put the program above in `src/main.ob` and run it with `oberon run`.

## What a user may write

- `--name`, `--name value`, `--name=value`, `-n`, `-n value`, `-nvalue`, and several short ones in a row, such as `-lt2`.
- After `--` everything is a plain argument, also one that begins with a hyphen. A single `-` is a plain argument.
- Names have to be complete: `--tim` is not `--times`.
- An option with a number or a text may be given once, a flag as often as you like.
- A text may be empty, as in `--name=`. One that begins with a hyphen has to be written `--name=-text`: in `--name --other` the text was
  forgotten, and that is `MissingValue`. A single `-` is a text.
- Plain arguments have to be as many as you declared with `Argument`. A program that declares none refuses every one.
- With commands, the first plain argument has to be one of them. The options of a command come after it.

There is no limit on the number or the length of arguments, options, commands and texts, except memory;
[LIMITS.md](LIMITS.md) gives the reason for each number in the source. So `prog *.txt` works for
as many files as the system hands over.

## Calls

`Spec`, `Result` and `Issue` are plain values: copy them as you like, there is nothing to close.

| Describe | |
|---|---|
| `Init(spec)` | Always first |
| `Flag(spec, name, short, help): INTEGER` | An option without a value. `short` is one letter, or `""` for none |
| `Integer(spec, name, short, low, high, help): INTEGER` | An option with a whole number from `low` to `high` |
| `Text(spec, name, short, help): INTEGER` | An option with a text, such as `--output FILE` |
| `Argument(spec, name, count, help): INTEGER` | A plain argument, such as `FILE`. `count` is `One`, `Optional`, `OneOrMore` or `AnyNumber`; the help shows `FILE`, `[FILE]`, `FILE...` or `[FILE...]` |
| `Command(spec, name, help): INTEGER` | A command. As soon as there is one, the user has to give one |
| `Scope(spec, command): INTEGER` | The options and plain arguments that you add from now on belong to this command. `""` means every command |
| `Hide(spec, name): INTEGER` | The option works, but the help does not show it |

These return `InvalidSpec` if a name is taken or not allowed, and `Argument` also if it would be unclear which one is which: when one that
has to be there comes after one that may be left out, or any after one that may be repeated. For `SOURCE... DEST` declare `OneOrMore` and
take the last one as the destination. That is a mistake in the program and not of the user, so an `ASSERT` is
the right check. Names have small letters, digits and `-`, and begin with a letter. `help` and `h` are taken.

| Read | |
|---|---|
| `CLI.Process.ParseProcess(spec, result, issue): INTEGER` | The arguments that the program was started with |
| `ParseList(spec, args, result, issue): INTEGER` | Your own list. `Append(args, text)` adds one at its end |
| `Parse(spec, args, count, result, issue): INTEGER` | The first `count` strings of an array |

| Ask the result | |
|---|---|
| `Present(result, name): BOOLEAN` | Whether the option was given |
| `GetInt(result, name, value): BOOLEAN` | Its number. `FALSE` if it was not given; then `value` is unchanged |
| `GetText(result, name, value): BOOLEAN` | Its text, in the same way |
| `Positional(result, index, value): BOOLEAN` | The plain argument at this place, from 0. `FALSE` behind the last one |
| `Selected(result): STRING` | The command |
| `HelpText(spec, program): STRING` | The help. `Help` writes the same as UTF-8 into an array of yours |

**A mistake in your program ends it.** If you ask for an option that you never declared, for the number or the text of an option of
another kind, or ask a `Result` that no call has filled, the program stops with a sentence such as this, so that a typing error does not
look like an option that was not given:

```text
CLI: the program asks for the option --tiems, but never declared it
```

## Mistakes of the user

`Explain(issue): STRING` says in English what is wrong, such as "the option --port needs a whole number from 1 to 65535", without a capital
and a full stop, so that it can stand after the name of your program. It never shows a value, nor a plain argument,
because either could be a password. The one thing it repeats is the name of an option that does not exist: at most 200 characters of it,
with control characters and those that change the direction of writing as `\u202e`.

`result` changes only with `Ok`. After any other status `issue` says where the mistake is: `status` is what the call returned (`Ok` after `HelpRequested`), `index` the
argument, from 0, `offset` the character in it, `option` the name without hyphens, or that of the plain argument that is missing, `command` the command before it, and `expected` what
the option needs: `FlagExpected` (101), `IntegerExpected` (102), `TextExpected` (103), or 0 if there is no such option.

| Name | Value | Meaning |
|---|---|---|
| `Ok` | 0 | |
| `HelpRequested` | 1 | `--help` or `-h`: print `HelpText`. Not an error |
| `InvalidSpec` | 2 | `Init` was not called |
| `InvalidArgs` | 3 | The system did not give an argument, it is not UTF-8 (then `expected` is `TextExpected`), or the array is shorter than `count` |
| `UnknownOption` | 4 | No such option, or not for this command |
| `MissingValue` | 5 | The number or the text is missing |
| `InvalidValue` | 6 | Not a whole number, outside its range, or a value for a flag |
| `Duplicate` | 7 | An option with a number or a text was given twice |
| `UnknownCommand` | 8 | No such command, or none was given |
| `NoSpace` | 9 | Only from `Help`: the array is too small |
| `MissingArgument` | 10 | A plain argument that has to be there is missing |
| `UnexpectedArgument` | 11 | More plain arguments than were declared |

`One`, `Optional`, `OneOrMore` and `AnyNumber` are 111 to 114.

## Speed

CPU time in an optimized build on an Apple M1, to read this many file names and take each with `Positional`:

| 100 | 5,000 | 50,000 |
|---|---|---|
| 2 ms | 30 ms | 0.3 s |

Options are looked up one after the other: 100 different ones with numbers take 8 ms, 1,000 take 0.9 s.

## Not supported

There are no optional values, no options that may be given several times with a value each, no numbers with a fraction, no lists of allowed
words, no plain argument after a repeated one, no commands within commands, no values from the environment, and no `--version` made for you.

## Running the tests

```sh
git clone https://github.com/frogfishio/oberon-cli.git
cd oberon-cli
gritpack sync
oberon run --member tests
```

Exit status 0 means that every test passed. A failure names the line that failed. `tests/process-check.sh` starts the program of
`examples` with real arguments, on Linux or macOS:

```sh
oberon build . --member examples --heap-stats -o demo
sh tests/process-check.sh ./demo .
```

They passed on macOS arm64 and Linux x86-64 with Oberon 1.2.0 and 1.3.1.

## Licence

MIT, see [LICENSE](LICENSE).
