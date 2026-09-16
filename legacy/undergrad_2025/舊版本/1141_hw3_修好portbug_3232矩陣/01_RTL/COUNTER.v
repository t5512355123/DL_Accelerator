module COUNTER #(
           parameter M        = 64,   // Rows of A, rows of C
           parameter K        = 128,  // Cols of A, rows of B
           parameter N        = 64   // Cols of B, cols of C
       )(
           input wire clk,
           input wire rst,
           input wire [1:0] mode,

           output reg [8:0] m0, n0, k0, ad0,
           output reg done_counter
       );

parameter VS_int8 = 32;
parameter VS_int4 = 64;
parameter VL = 16;
parameter AD = 16;



parameter INT8 = 2'b00;
parameter INT4 = 2'b01;
parameter INT4_VSQ = 2'b10;

wire [6:0] VS = (mode==INT8) ? VS_int8 : VS_int4;

always @(posedge clk or posedge rst)
begin
    if (rst)
    begin
        m0 <= 0;
        n0 <= 0;
        k0 <= 0;
        ad0 <= 0;
        done_counter <= 0;
    end
    else
    begin
        ad0 <= (ad0==AD-1) ? 0 : ad0 + 1;

        if (ad0 == AD-1)
        begin
            k0 <= (k0==K-VS) ? 0 : k0 + VS;
        end

        if (k0 == K-VS && ad0 == AD-1)
        begin
            n0 <= (n0==N-AD) ? 0 : n0 + AD;
        end

        if (n0 == N-AD && k0 == K-VS && ad0 == AD-1)
        begin
            m0 <= (m0==M-VL) ? 0 : m0 + VL;
        end

        if (m0 == M-VL && n0 == N-AD && k0 == K-VS && ad0 == AD-1)
        begin
            done_counter <= 1;
        end
    end

end
endmodule
