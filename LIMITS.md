# Limits

Arguments, options, commands and texts may have any number and any length, except memory. The numbers here do not limit what a program
can accept, but for the whole numbers of `Integer`, which are those of Oberon.

## whole-numbers-of-oberon
- Value: 9223372036854775807, 9223372036854775806, 922337203685477580
- Why: These are the largest `INTEGER`, its negative counterpart (`Lowest` is one below that), and a tenth of it, which shows that one more
  digit would be too many. A larger number has no place in the result.
- At the limit: an argument beyond it is `InvalidValue`, as is one outside the range of the option. `Explain` names only a bound that you set,
  not these. For a larger number take a text.

## bytes-of-a-number
- Value: 8, 7
- Why: An `INTEGER` has 8 bytes, numbered 0 to 7. The lists inside a `Spec` hold their numbers in this form.
- At the limit: nothing happens. A list may hold any number of them.

## hyphens
- Value: 2
- Why: A long option begins with two hyphens and has a name after them. `--` alone ends the options.
- At the limit: `--` with nothing after it makes all that follows plain arguments.

## name-in-a-message
- Value: 200
- Why: `Explain` repeats the name of an option that does not exist, and that comes from the user. 200 characters are two or three lines of a
  terminal, more than any real name needs.
- At the limit: the name is cut there and ends with `...`. `Issue.option` holds all of it.
