module pong_renderer (
    input wire [5:0] x,
    input wire [5:0] y,
    input wire [5:0] ball_x,
    input wire [5:0] ball_y,
    input wire [5:0] pad1_y,
    input wire [5:0] pad2_y,
    input wire [3:0] score1,
    input wire [3:0] score2,
    input wire game_over,
    output wire [23:0] rgb
);

function [14:0] font(input [3:0] n);
    case (n)
        4'd0: font = 15'b111_101_101_101_111;
        4'd1: font = 15'b010_110_010_010_111;
        4'd2: font = 15'b111_001_111_100_111;
        4'd3: font = 15'b111_001_111_001_111;
        4'd4: font = 15'b101_101_111_001_001;
        4'd5: font = 15'b111_100_111_001_111;
        4'd6: font = 15'b111_100_111_101_111;
        4'd7: font = 15'b111_001_001_001_001;
        4'd8: font = 15'b111_101_111_101_111;
        4'd9: font = 15'b111_101_111_001_111;
        default: font = 15'b0;
    endcase
endfunction

wire in_pad1 = (4<=x)&&(x<=6)&&(pad1_y<=y)&&(y<pad1_y+6'd12);
wire in_pad2 = (57<=x)&&(x<=59)&&(pad2_y<=y)&&(y<pad2_y+6'd12);
wire in_ball = !game_over && (ball_x<=x)&&(x<ball_x+6'd4)&&(ball_y<=y)&&(y<ball_y+6'd4);
wire in_net  = (x==31) && !y[1];

wire in_rows = (2<=y)&&(y<12);
wire in_s1 = in_rows && (22<=x)&&(x<28);
wire in_s2 = in_rows && (36<=x)&&(x<42);

wire [5:0] left_edge = in_s2 ? 6'd36 : 6'd22;
wire [5:0] dx = x - left_edge;
wire [5:0] dy = y - 6'd2;
wire [3:0] bit_num = {1'b0,dy[3:1]}*4'd3 + {2'b0,dx[2:1]};   
wire [14:0] shape = font(in_s2 ? score2 : score1);
wire in_digit = (in_s1 || in_s2) && shape[4'd14 - bit_num];

wire winner = game_over && ((in_s1 && score1==9) || (in_s2 && score2==9));

assign rgb = in_ball ? 24'h00FF00 :
             (in_pad1 || in_pad2) ? 24'hFFFFFF :
             in_digit ? (winner ? 24'hFFFF00 : 24'hFFFFFF) :
             in_net ? 24'h555555 : 24'h000000;

endmodule
