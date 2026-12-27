# Changelog

## 1.0.0

- The first version.
- Provide a declarative command-line parser and generated help. Arguments, options, commands and texts may have any
  number and any length.
- Plain arguments are declared as options are, stand in the help, and are counted: a missing one and one too many are mistakes of the user.
- Options are flags, whole numbers in a range, and texts. `Explain` makes a sentence for the user from an `Issue`, without a value.
- A program that asks for an option that it never declared, or for a value of another kind, ends with a sentence that names the option.
- LIMITS.md gives the reason for each number in the source.
- License first-party package material under MIT.
