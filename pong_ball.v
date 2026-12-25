module pong_ball (
    input wire clk,
input wire reset,
input wire [5:0] ball_y,
output reg [5:0] ball_x,
output reg [3:0] score
);


wire caught;
assign caught = (ball_x==7)&&(15<=ball_y)&&(ball_y<=29);


wire missed;
assign missed = (ball_x==0);


always @(posedge clk) begin
ball_x <= (reset||caught||missed) ? 30 : ball_x-1;
score <= reset ? 0 : (missed ? score+1 : score);
end


endmodule