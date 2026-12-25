module tb_pong_renderer;
    reg [5:0] x, y;
reg [5:0] ball_x, ball_y;
wire [23:0] rgb;
pong_renderer dut (.x(x), .y(y), .ball_x(ball_x), .ball_y(ball_y), .rgb(rgb));


reg clk=0;
always #5 clk=~clk;
reg reset;
wire [5:0] game_x;
wire [3:0] score;
integer i;
pong_ball game (.clk(clk), .reset(reset), .ball_y(ball_y), .ball_x(game_x), .score(score));


task draw_frame(input string filename);
integer svg, col, row;
begin
svg = $fopen(filename, "w");
if (svg == 0) $fatal(1, "Could not open %s", filename);
$fdisplay(svg, "<svg xmlns='http://www.w3.org/2000/svg' width='640' height='480' viewBox='0 0 64 48' shape-rendering='crispEdges'>");
$fdisplay(svg, "<rect width='64' height='48' fill='black'/>");


for (row = 0; row < 48; row = row + 1) begin
for (col = 0; col < 64; col = col + 1) begin
x = col;
y = row;
#1;
if (rgb != 24'h000000) begin
$fdisplay(svg, "<rect fill='#%06h' x='%0d' y='%0d' width='1' height='1'/>", rgb, col, row);
end
end
end


$fdisplay(svg, "</svg>");
$fclose(svg);
end
endtask


initial begin
ball_x = 30; ball_y = 22;
x = 34; y = 22; #1;
if (rgb !== 24'h000000) $fatal(1, "Expected black, got %h", rgb);
x = 33; y = 22; #1;
if (rgb !== 24'h00FF00) $fatal(1, "Expected green, got %h", rgb);
x = 4; y = 18; #1;
if (rgb !== 24'hFFFFFF) $fatal(1, "Expected white, got %h", rgb);
draw_frame("frame1.svg");


ball_x = 42; ball_y = 27;
x = 33; y = 22; #1;
if (rgb !== 24'h000000) $fatal(1, "Old ball pixel didn't clear");
x = 45; y = 30; #1;
if (rgb !== 24'h00FF00) $fatal(1, "New ball pixel isn't green");
draw_frame("frame2.svg");




// miss
ball_y = 40; reset = 1;
@(posedge clk); #1; reset = 0;
if (game_x !== 30 || score !== 0) $fatal(1, "Reset didn't work");
for (i = 0; i < 30; i = i + 1) begin
@(posedge clk); #1;
end
if (game_x !== 0 || score !== 0) $fatal(1, "Ball should be at the left edge");
@(posedge clk); #1;
if (game_x !== 30 || score !== 1) $fatal(1, "Miss should score and reset the ball");
$display("score after miss = %0d", score);
ball_x = game_x;
draw_frame("frame3.svg");


// paddle catches it
ball_y = 22; reset = 1;
@(posedge clk); #1; reset = 0;
for (i = 0; i < 23; i = i + 1) begin
@(posedge clk); #1;
end
if (game_x !== 7) $fatal(1, "Ball should be touching the paddle");
@(posedge clk); #1;
if (game_x !== 30 || score !== 0) $fatal(1, "Catch should reset with no point");


$display("PASS: score and ball reset work");
$finish;
end
endmodule