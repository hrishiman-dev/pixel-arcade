module pong_game (
    input wire clk,
    input wire reset,
    input wire p1_up, p1_down,
    input wire p2_up, p2_down,
    input wire two_player,
    input wire again,          
    output reg [5:0] ball_x, ball_y,
    output reg [5:0] pad1_y, pad2_y,
    output reg [3:0] score1, score2,
    output wire game_over
);

assign game_over = (score1==9)||(score2==9);

reg right, down;     
reg steep;           
reg half;            
reg [3:0] speed;     
reg [3:0] acc;
reg [5:0] wait_time; 
reg [2:0] ai_count;

wire [4:0] sum = {1'b0,acc} + {1'b0,speed};
wire step = sum[4];

wire touch1 = (ball_y+6'd3 >= pad1_y) && (ball_y <= pad1_y+6'd11);
wire touch2 = (ball_y+6'd3 >= pad2_y) && (ball_y <= pad2_y+6'd11);

wire hit1 = !right && (ball_x==7)  && touch1;
wire hit2 =  right && (ball_x==53) && touch2;
wire point2 = !right && (ball_x==0);   
wire point1 =  right && (ball_x==60);   

wire [5:0] hit_pad = right ? pad2_y : pad1_y;
wire top_part    = (ball_y+6'd2) < (hit_pad+6'd4);
wire bottom_part = (ball_y+6'd2) > (hit_pad+6'd7);


wire ai_go   = right && (ball_x>=34) && (ai_count<3);
wire ai_up   = ai_go && (ball_y+6'd2 < pad2_y+6'd5);
wire ai_down = ai_go && (ball_y+6'd2 > pad2_y+6'd7);

wire up2   = two_player ? p2_up   : ai_up;
wire down2 = two_player ? p2_down : ai_down;

wire move_y = steep || half;

always @(posedge clk) begin
    if (reset || (game_over && again)) begin
        ball_x <= 30;  ball_y <= 22;
        pad1_y <= 18;  pad2_y <= 18;
        score1 <= 0;   score2 <= 0;
        right <= 0;    down <= 1;
        steep <= 0;    half <= 0;
        speed <= 8;    acc <= 0;
        wait_time <= 45;
        ai_count <= 0;
    end else if (!game_over) begin
        ai_count <= ai_count + 1;

        if (p1_up && !p1_down && pad1_y>0)  pad1_y <= pad1_y - 1;
        if (p1_down && !p1_up && pad1_y<36) pad1_y <= pad1_y + 1;
        if (up2 && !down2 && pad2_y>0)      pad2_y <= pad2_y - 1;
        if (down2 && !up2 && pad2_y<36)     pad2_y <= pad2_y + 1;

        if (wait_time != 0) begin
            wait_time <= wait_time - 1;
        end else begin
            acc <= sum[3:0];
            if (step) begin
                if (point1 || point2) begin
                    if (point1) score1 <= score1 + 1;
                    if (point2) score2 <= score2 + 1;
                    ball_x <= 30;  ball_y <= 22;
                    right <= point1;
                    steep <= 0;    half <= 0;
                    speed <= 8;    acc <= 0;
                    wait_time <= 45;
                end else begin
                    if (hit1 || hit2) begin
                        right <= !right;
                        ball_x <= hit1 ? 6'd8 : 6'd52;
                        if (speed<14) speed <= speed + 1;
                        steep <= top_part || bottom_part;
                        if (top_part)    down <= 0;
                        if (bottom_part) down <= 1;
                    end else begin
                        ball_x <= right ? ball_x + 6'd1 : ball_x - 6'd1;
                    end

                    half <= !half;
                    if (move_y) begin
                        if ((hit1||hit2) ? (top_part || (!bottom_part && !down)) : !down) begin
                            if (ball_y==0) begin down <= 1; ball_y <= 1; end
                            else ball_y <= ball_y - 1;
                        end else begin
                            if (ball_y==44) begin down <= 0; ball_y <= 43; end
                            else ball_y <= ball_y + 1;
                        end
                    end
                end
            end
        end
    end
end

endmodule
