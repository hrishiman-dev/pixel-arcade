# Pixel Arcade

Pong playable in the browser, where every pixel is drawn by a Verilog simulation running live. The game logic (ball physics, paddles, scoring) is written in Verilog, compiled to WebAssembly with Verilator + Emscripten, and the browser just supplies the keyboard and the canvas.

## Play

Open `index.html` in any browser. No build or install needed.

- `1` - play against the computer
- `2` - two players
- `W`/`S` or arrow keys - move paddle (2P: W/S = left, arrows = right)
- `SPACE` - start / pause
- `R` - restart

First to 9 wins. The ball speeds up on every paddle hit, and where it lands on your paddle sets the bounce angle.

## How it works

- `pong_game.v` - all game state and logic. Clocked: one clock pulse = one frame step. Ball, both paddles, scores, serve, and the computer opponent.
- `pong_renderer.v` - combinational. Given the game state, answers "what color is pixel (x,y)?" for the 64x48 screen. No clock, no memory.
- `pong_top.v` - wires the two together.
- `web/` - browser glue (WASM wrapper + canvas), no game rules in it.

Ball speed is fractional: every frame an accumulator adds the current speed value, and the ball moves one pixel when it overflows. Each paddle hit raises the speed by 1, capped. The computer opponent only chases the ball once it crosses midcourt and only moves 3 of every 8 frames, which is what makes it beatable.

## Build from source

```
./build.sh
```

Requires Verilator and Emscripten. Playing the included `index.html` needs neither.

## Tests

```
iverilog -g2012 -s tb_pong_renderer -o sim tb_pong_renderer.v pong_game.v pong_renderer.v
vvp sim
```