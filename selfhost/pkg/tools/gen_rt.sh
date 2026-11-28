#!/bin/bash
# selfhost/pkg/runtime.ll is the portable LLVM part of the runtime (hand written, in tools/runtime_base.ll).
# The C part (runtime/*.c) is NOT embedded as LLVM text any more: it is compiled by the clang of the machine
# (tools/build_rt.sh -> nvrt.a) and linked with every program.  So this script only copies the file.
# usage:  bash selfhost/pkg/tools/gen_rt.sh
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
cp "$HERE/runtime_base.ll" "$HERE/../runtime.ll"
echo "runtime.ll = runtime_base.ll ($(wc -l < "$HERE/../runtime.ll" | tr -d ' ') lines)"
