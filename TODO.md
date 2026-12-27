# CLI: what remains

Each of these can be added without changing a program that uses CLI today.

- [ ] `Choice(spec, name, short, words, help)`: an option with one of a fixed list of words, such as `--format json`. Take a text and
      compare it until then.
- [ ] `Real(spec, name, short, low, high, help)` and `GetReal`: numbers with a fraction. Take a text and read it with `Text.ParseReal`.
- [ ] `Default(spec, name, text)`: the help shows `(default 8080)`. Write it into the help text until then.
- [ ] A text option that may be given several times, such as `--exclude A --exclude B`, read with `GetTextAt(result, name, index, value)`.
- [ ] `Version(spec, text)`: what `--version` prints.
- [ ] `SOURCE... DEST`: a plain argument after a repeated one. Declare `OneOrMore` and take the last one until then.
