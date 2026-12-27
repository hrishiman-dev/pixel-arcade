module tb_pong_renderer;

reg clk=0;
always #5 clk=~clk;

reg reset=0, p1_up=0, p1_down=0, p2_up=0, p2_down=0, two_player=0, again=0;
reg [5:0] x=0, y=0;
wire [23:0] rgb;
wire [3:0] score1, score2;
wire game_over;
integer i;

pong_top dut (.clk(clk), .reset(reset), .p1_up(p1_up), .p1_down(p1_down),
    .p2_up(p2_up), .p2_down(p2_down), .two_player(two_player), .again(again),
    .x(x), .y(y), .rgb(rgb), .score1(score1), .score2(score2), .game_over(game_over));

task frame; begin @(posedge clk); #1; end endtask

task check(input integer ok, input [255:0] what);
    if (!ok) $fatal(1, "FAIL: %0s", what);
endtask

task pixel(input [5:0] px, input [5:0] py, input [23:0] want);
    begin
        x = px; y = py; #1;
        if (rgb !== want) $fatal(1, "pixel (%0d,%0d) is %h, expected %h", px, py, rgb, want);
    end
endtask

task new_game; begin reset = 1; frame; reset = 0; end endtask

task put_ball(input [5:0] bx, input [5:0] by, input r, input d);
    begin
        @(negedge clk);
        dut.game.ball_x = bx; dut.game.ball_y = by;
        dut.game.right = r;   dut.game.down = d;
        dut.game.wait_time = 0; dut.game.acc = 15;
        dut.game.steep = 1;   dut.game.speed = 8;
    end
endtask

task draw_frame(input string filename);
    integer svg, col, row;
    begin
        @(negedge clk);
        svg = $fopen(filename, "w");
        if (svg == 0) $fatal(1, "Could not open %s", filename);
        $fdisplay(svg, "<svg xmlns='http://www.w3.org/2000/svg' width='640' height='480' viewBox='0 0 64 48' shape-rendering='crispEdges'>");
        $fdisplay(svg, "<rect width='64' height='48' fill='black'/>");
        for (row = 0; row < 48; row = row + 1) begin
            for (col = 0; col < 64; col = col + 1) begin
                x = col; y = row;
                #0;
                #0;
                if (rgb != 24'h000000)
                    $fdisplay(svg, "<rect fill='#%06h' x='%0d' y='%0d' width='1' height='1'/>", rgb, col, row);
            end
        end
        $fdisplay(svg, "</svg>");
        $fclose(svg);
    end
endtask

initial begin
    new_game;
    pixel(4,18,24'hFFFFFF); pixel(6,29,24'hFFFFFF); pixel(7,18,0);
    pixel(57,18,24'hFFFFFF);
    pixel(30,22,24'h00FF00); pixel(33,25,24'h00FF00); pixel(34,22,0);
    draw_frame("frame1.svg");

    two_player = 1; p1_up = 1; p2_down = 1;
    for (i=0;i<60;i=i+1) frame;
    check(dut.game.pad1_y==0 && dut.game.pad2_y==36, "paddle limits");
    p1_up = 0; p2_down = 0; two_player = 0;

    new_game; put_ball(20,0,0,0); frame;
    check(dut.game.ball_y==1 && dut.game.down, "top wall");
    put_ball(20,44,0,1); frame;
    check(dut.game.ball_y==43 && !dut.game.down, "bottom wall");

    new_game; put_ball(7,22,0,1); frame;
    check(dut.game.right && dut.game.ball_x==8 && dut.game.speed==9, "left hit");

    new_game; put_ball(7,17,0,1); frame;
    check(dut.game.right && !dut.game.down && dut.game.ball_y==16, "top edge angle");
   
    new_game; put_ball(7,15,0,1); frame;  check(dut.game.right, "top corner");
    new_game; put_ball(7,29,0,1); frame;  check(dut.game.right, "bottom corner");
    new_game; put_ball(7,14,0,1); frame;  check(!dut.game.right, "just above is a miss");
    new_game; put_ball(7,30,0,1); frame;  check(!dut.game.right, "just below is a miss");

    new_game; put_ball(53,22,1,1); frame;
    check(!dut.game.right && dut.game.ball_x==52, "right hit");

    new_game; put_ball(7,22,0,1); dut.game.speed = 14; dut.game.acc = 15; frame;
    check(dut.game.right && dut.game.speed==14, "speed cap");

    new_game; put_ball(0,40,0,1); frame;
    check(score2==1 && score1==0 && dut.game.ball_x==30 && dut.game.wait_time==45, "right side scores");
    for (i=0;i<45;i=i+1) frame;
    check(dut.game.ball_x==30, "ball waits before serve");
    put_ball(60,2,1,1); frame;
    check(score1==1 && dut.game.right, "left side scores, serves toward loser");
    draw_frame("frame2.svg");

    @(negedge clk); dut.game.score1 = 8;
    put_ball(60,2,1,1); frame;
    check(score1==9 && game_over, "game over");
    for (i=0;i<100;i=i+1) frame;
    check(score1==9 && dut.game.ball_x==30, "frozen after win");
    pixel(30,22,0); pixel(22,2,24'hFFFF00);
    draw_frame("frame3.svg");
    again = 1; frame; again = 0;
    check(score1==0 && score2==0 && !game_over, "play again");

    $display("PASS: all pong checks");
    $finish;
end

endmodule
