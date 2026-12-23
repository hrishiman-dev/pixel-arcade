module pong_renderer (
    input wire [5:0] x,
input wire [5:0] y,
input wire [5:0] ball_x,
input wire [5:0] ball_y,
output wire [23:0] rgb
);


wire in_paddle;
assign in_paddle = (4<=x)&&(x<=6)&&(18<=y)&&(y<=29);


wire in_ball;
assign in_ball=(ball_x<=x)&&(x<ball_x+4)&&(ball_y<=y)&&(y<ball_y+4);


assign rgb = in_ball ? 24'h00FF00 : (in_paddle ? 24'hFFFFFF : 24'h000000);


endmodule