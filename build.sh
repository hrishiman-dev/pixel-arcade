#!/bin/sh
# Verilog -> C++ (Verilator) -> WebAssembly (Emscripten) -> index.html
# needs verilator and emcc installed (mac: brew install verilator emscripten)
set -e
cd "$(dirname "$0")"
verilator -Wno-fatal --cc pong_top.v pong_game.v pong_renderer.v --top-module pong_top -Mdir obj_dir
ROOT="${VERILATOR_ROOT:-$(verilator -V | awk '/VERILATOR_ROOT/ {print $3; exit}')}"
em++ -O2 -std=c++14 -Iobj_dir -I"$ROOT/include" -I"$ROOT/include/vltstd" \
  web/sim_main.cpp obj_dir/*.cpp "$ROOT/include/verilated.cpp" \
  -s SINGLE_FILE=1 -s ENVIRONMENT=web,node -s "EXPORTED_RUNTIME_METHODS=['HEAPU8']" \
  --shell-file web/shell.html -o index.html
echo "built index.html"
