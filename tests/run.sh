#!/usr/bin/env bash
# Run all tests: unit (no plugins, -u NONE) and integration (full config).
set -u
cd "$(dirname "$0")/.."
CFG="$PWD"
fail=0
run() { # $1 = spec, rest = nvim args
  local spec="$1"; shift
  out=$(timeout 120 nvim --headless "$@" -c "luafile $CFG/tests/harness.lua" -c "luafile $CFG/$spec" -c "lua T.finish('$spec')" 2>&1)
  local rc=$?
  echo "$out" | grep -E "FAIL|SKIP|passed|^     |Error|error" || true
  [ $rc -ne 0 ] && { echo ">> $spec exited with $rc"; fail=1; }
}
for f in tests/unit/*_spec.lua; do
  run "$f" -u NONE --cmd "set rtp^=$CFG" --cmd "lua package.path = '$CFG/lua/?.lua;$CFG/lua/?/init.lua;' .. package.path"
done
if [ "${1:-}" != "--unit" ]; then
  for f in tests/integration/*_spec.lua; do run "$f"; done
fi
[ $fail -eq 0 ] && echo "ALL TESTS PASSED" || echo "SOME TESTS FAILED"
exit $fail
