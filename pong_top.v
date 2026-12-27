module pong_top (
    input wire clk,
    input wire reset,
    input wire p1_up, p1_down,
    input wire p2_up, p2_down,
    input wire two_player,
    input wire again,
    input wire [5:0] x, y,
    output wire [23:0] rgb,
    output wire [3:0] score1, score2,
    output wire game_over
);

wire [5:0] ball_x, ball_y, pad1_y, pad2_y;

pong_game game (
    .clk(clk), .reset(reset),
    .p1_up(p1_up), .p1_down(p1_down), .p2_up(p2_up), .p2_down(p2_down),
    .two_player(two_player), .again(again),
    .ball_x(ball_x), .ball_y(ball_y), .pad1_y(pad1_y), .pad2_y(pad2_y),
    .score1(score1), .score2(score2), .game_over(game_over)
);

pong_renderer screen (
    .x(x), .y(y), .ball_x(ball_x), .ball_y(ball_y), .pad1_y(pad1_y), .pad2_y(pad2_y),
    .score1(score1), .score2(score2), .game_over(game_over), .rgb(rgb)
);

endmodule
