#!/bin/sh
# process-check.sh PROGRAM FOLDER: start the program of examples, built with --heap-stats, with real arguments. Its files go into FOLDER.
set -eu
exe=$1
scratch=$(cd "$2" && pwd -P)
work=$(mktemp -d "$scratch/cli-vectors.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT HUP INT TERM
run() {
  label=$1; shift
  rc=0
  "$exe" "$@" >"$work/$label.out" 2>"$work/$label.rawerr" || rc=$?
  grep -F 'live_records=0' "$work/$label.rawerr" >/dev/null
  if grep -E 'live_records=[1-9]' "$work/$label.rawerr" >/dev/null; then exit 1; fi
  sed '/^heap capacity=/d' "$work/$label.rawerr" >"$work/$label.err"
  printf '%s\n' "$rc" >"$work/$label.status"
}
printf '%s\n' 'command=serve port=8080 root=. verbose=1 quiet=1' 'arg=-file' >"$work/serve.expected"
run grouped serve -vq -p8080 -- -file
[ "$(cat "$work/grouped.status")" = 0 ]
cmp "$work/serve.expected" "$work/grouped.out"
[ ! -s "$work/grouped.err" ]
run long serve --verbose --quiet --port=8080 -- -file
[ "$(cat "$work/long.status")" = 0 ]
cmp "$work/serve.expected" "$work/long.out"
[ ! -s "$work/long.err" ]
printf '%s\n' 'command=inspect verbose=0 quiet=0' 'arg=-file' >"$work/inspect.expected"
run inspect inspect -- -file
[ "$(cat "$work/inspect.status")" = 0 ]
cmp "$work/inspect.expected" "$work/inspect.out"
[ ! -s "$work/inspect.err" ]
printf '%s\n' 'command=inspect verbose=0 quiet=0' 'arg=café' 'arg=' >"$work/unicode.expected"
run unicode inspect -- 'café' ''
[ "$(cat "$work/unicode.status")" = 0 ]
cmp "$work/unicode.expected" "$work/unicode.out"
[ ! -s "$work/unicode.err" ]
printf "%s\n" "command=serve port=8080 root=a folder verbose=0 quiet=0" >"$work/root.expected"
run root serve --root "a folder"
[ "$(cat "$work/root.status")" = 0 ]
cmp "$work/root.expected" "$work/root.out"
run help --help
[ "$(cat "$work/help.status")" = 0 ]
[ ! -s "$work/help.err" ]
grep -F 'serve' "$work/help.out" >/dev/null
grep -F 'inspect' "$work/help.out" >/dev/null
grep -F -- '--port' "$work/help.out" >/dev/null
if grep -F 'secret' "$work/help.out" >/dev/null; then exit 1; fi
run noargs
[ "$(cat "$work/noargs.status")" = 0 ]
cmp "$work/help.out" "$work/noargs.out"
[ ! -s "$work/noargs.err" ]
number='the option --port needs a whole number from 1 to 65535'
for label in range duplicate unknown missing text hidden scope negative empty overlong flood help-value bytes command; do
  case "$label" in
    range) run "$label" serve --port=65536; expected=$number ;;
    duplicate) run "$label" serve --port=1 --port=2; expected='the option --port was given twice' ;;
    unknown) run "$label" serve --por; expected='the option --por does not exist' ;;
    missing) run "$label" serve -vp; expected=$number ;;
    text) run "$label" serve --root --port=1; expected='the option --root needs a text; if that begins with a hyphen, write --root=TEXT' ;;
    hidden) run "$label" serve --secret=987654; expected='the option --secret needs a whole number from 1 to 9' ;;
    scope) run "$label" inspect --port=1; expected='the option --port belongs to the command serve, not to inspect' ;;
    negative) run "$label" serve -p -1; expected=$number ;;
    empty) run "$label" serve --port=; expected=$number ;;
    overlong) token=$(printf '%0300dx' 0); run "$label" serve -p "$token"; expected=$number ;;
    flood) token=$(printf '%0200d' 0); run "$label" serve "--$token$token"; expected="the option --$token... does not exist" ;;
    help-value) run "$label" serve --help=1; expected='the option --help takes no value' ;;
    bytes) token=$(printf 'a\377'); run "$label" serve "$token"; expected='argument 2 is not a text in UTF-8' ;;
    command) run "$label" 987654; expected='argument 1 is not a command; there are: serve, inspect' ;;
  esac
  [ "$(cat "$work/$label.status")" = 2 ]
  [ ! -s "$work/$label.out" ]
  printf "%s\n" "demo: $expected; try --help" >"$work/$label.expected"
  cmp "$work/$label.expected" "$work/$label.err"
done
if grep -F 987654 "$work/hidden.err" "$work/command.err" >/dev/null; then exit 1; fi
# prog *.txt in a folder with 5,000 files, and one argument of 100,000 characters
mkdir "$work/files"
(cd "$work/files" && i=0 && while [ $i -lt 5000 ]; do : >"file number $i.txt"; i=$((i + 1)); done)
exe=$(cd "$(dirname "$exe")" && pwd)/$(basename "$exe")
cd "$work/files"
{ printf '%s\n' 'command=inspect verbose=0 quiet=1'; printf 'arg=%s\n' *.txt; } >"$work/files.expected"
run files inspect -q -- *.txt
[ "$(cat "$work/files.status")" = 0 ]
cmp "$work/files.expected" "$work/files.out"
[ "$(wc -l <"$work/files.out")" -eq 5001 ]
token=$(printf '%0100000d' 0)
printf '%s\n' 'command=inspect verbose=0 quiet=0' "arg=$token" >"$work/longest.expected"
run longest inspect "$token"
[ "$(cat "$work/longest.status")" = 0 ]
cmp "$work/longest.expected" "$work/longest.out"
printf '%s\n' 'All calls gave what they should.'
