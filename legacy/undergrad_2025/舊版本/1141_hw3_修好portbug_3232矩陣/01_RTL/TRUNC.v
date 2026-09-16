module TRUNC #(
           parameter M           = 8,
           parameter N           = 8,
           parameter I_LEN      = 40,
           parameter O_LEN     = 16,
           parameter CHUNK = 2
       )(
           input [M*N*I_LEN-1:0] i_1D,
           input i_valid,

           output reg [M*N*O_LEN-1:0] o_1D,
           output wire o_valid
       );

reg [I_LEN-1:0] i_2D [0: M-1][0: N-1]; // 輸入重塑為2D陣列
reg [O_LEN-1:0] o_2D [0: M-1][0: N-1];
integer i, j;
assign o_valid = i_valid;

always @(*)
begin
    for (i = 0; i < M; i = i + 1)
    begin
        for (j = 0; j < N; j = j + 1)
        begin
            // 重塑輸入為2D陣列
            i_2D[i][j] = i_1D[(i*N + j)*I_LEN +: I_LEN];

            o_2D[i][j] = i_2D[i][j][O_LEN-1:0];
            // 截斷
            o_1D[(i*N + j)*O_LEN +: O_LEN] = i_2D[i][j][O_LEN-1:0];

        end
    end
end
endmodule

