#!/bin/sh
# Exercise the actual process boundary; use a fresh private child of scratch.
set -eu
exe=$1
scratch=$2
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
printf '%s\n' 'command=serve port=8080 verbose=1 quiet=1' 'arg=-file' >"$work/serve.expected"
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
for label in range duplicate unknown missing hidden scope negative empty overlong; do
  case "$label" in
    range) run "$label" serve --port=65536; expected='error argument=1 offset=12 option=port' ;;
    duplicate) run "$label" serve --port=1 --port=2; expected='error argument=2 offset=2 option=port' ;;
    unknown) run "$label" serve --por; expected='error argument=1 offset=2 option=por' ;;
    missing) run "$label" serve -vp; expected='error argument=1 offset=2 option=port' ;;
    hidden) run "$label" serve --secret=987654; expected='error argument=1 offset=15 option=secret' ;;
    scope) run "$label" inspect --port=1; expected='error argument=1 offset=2 option=port' ;;
    negative) run "$label" serve -p -1; expected='error argument=2 offset=2 option=port' ;;
    empty) run "$label" serve --port=; expected='error argument=1 offset=7 option=port' ;;
    overlong) token=$(printf '%0257d' 0); run "$label" serve -p "$token"; expected='error argument=2 offset=257 option=port' ;;
  esac
  [ "$(cat "$work/$label.status")" = 2 ]
  [ ! -s "$work/$label.out" ]
  printf '%s\n' "$expected" >"$work/$label.expected"
  cmp "$work/$label.expected" "$work/$label.err"
done
token=$(printf '%0257d' 0)
run longpos inspect -- "$token"
[ "$(cat "$work/longpos.status")" = 0 ]
printf 'command=inspect verbose=0 quiet=0\narg=%s\n' "$token" >"$work/longpos.expected"
cmp "$work/longpos.expected" "$work/longpos.out"
[ ! -s "$work/longpos.err" ]
set -- inspect --
i=1
while [ "$i" -le 63 ]; do
  set -- "$@" "arg$i"
  i=$((i + 1))
done
run many "$@"
[ "$(cat "$work/many.status")" = 0 ]
[ "$(wc -l <"$work/many.out")" = 64 ]
grep -Fx 'arg=arg63' "$work/many.out" >/dev/null
[ ! -s "$work/many.err" ]
if grep -F '987654' "$work/hidden.err" >/dev/null; then exit 1; fi
printf '%s\n' 'CLI process vectors passed'
