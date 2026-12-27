#!/bin/sh
# misuse-check.sh PROGRAM FOLDER: the program of tests/misuse has to end at each mistake, with a sentence that names the option.
set -eu
exe=$1 out=$(cd "$2" && pwd -P)/misuse.out
"$exe" 0
n=0
while read -r word; do
  n=$((n + 1))
  if "$exe" $n >"$out" 2>&1; then echo "mistake $n did not end the program"; exit 1; fi
  if ! grep "^CLI: the program asks for " "$out" | grep -F -e "$word" >/dev/null; then echo "mistake $n: no sentence with $word"; cat "$out"; exit 1; fi
done <<'END'
--lout, but never declared it
--prot, but never declared it
--flie, but never declared it
number of the option --loud,
number of the option --file,
text of the option --loud,
text of the option --port,
--loud in a Result that was never filled
plain argument in a Result that was never filled
command in a Result that was never filled
END
[ $n = 10 ]
