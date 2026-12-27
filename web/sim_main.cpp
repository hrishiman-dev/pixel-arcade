#include <cstdint>
#include <emscripten.h>
#include "Vpong_top.h"
#include "verilated.h"

static Vpong_top top;
static uint8_t pixels[64 * 48 * 4];
double sc_time_stamp() { return 0; }

static void tick() {
    top.clk = 0; top.eval();
    top.clk = 1; top.eval();
    top.clk = 0; top.eval();
}

extern "C" {

EMSCRIPTEN_KEEPALIVE void game_reset() {
    top.reset = 1; tick(); top.reset = 0;
}

EMSCRIPTEN_KEEPALIVE void game_frame(int keys) {
    top.p1_up = keys & 1;           top.p1_down = (keys >> 1) & 1;
    top.p2_up = (keys >> 2) & 1;    top.p2_down = (keys >> 3) & 1;
    top.two_player = (keys >> 4) & 1;
    top.again = (keys >> 5) & 1;
    tick();
}

EMSCRIPTEN_KEEPALIVE uint8_t* game_draw() {
    int i = 0;
    for (int y = 0; y < 48; y++) {
        for (int x = 0; x < 64; x++) {
            top.x = x; top.y = y; top.eval();
            uint32_t c = top.rgb;
            pixels[i++] = c >> 16;
            pixels[i++] = c >> 8;
            pixels[i++] = c;
            pixels[i++] = 255;
        }
    }
    return pixels;
}

EMSCRIPTEN_KEEPALIVE int game_is_over() { return top.game_over; }
EMSCRIPTEN_KEEPALIVE int game_score(int player) { return player == 1 ? top.score1 : top.score2; }

}
