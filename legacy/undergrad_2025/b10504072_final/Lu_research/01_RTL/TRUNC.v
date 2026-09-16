module TRUNC #(
           parameter I_LEN      = 40,
           parameter O_LEN     = 16
       )(
           input clk,
           input rst,
           input [16*I_LEN -1:0] i_1D,
           input i_valid,
           input [4:0]i_cnt,

           output wire  [16*O_LEN-1:0] o_1D,
           output wire o_valid,
           output wire [4:0]o_cnt
       );


//================
// reg wire
//================
integer i;
reg [4:0] cnt_r, cnt_w;
reg valid_r, valid_w;
reg [16*O_LEN-1:0] o_1D_w, o_1D_r;

assign o_cnt = cnt_r;
assign o_valid = valid_r;
assign o_1D = o_1D_r;
//================
// Seq
//================
always @(posedge clk or posedge rst)
begin
    if (rst)
    begin
        cnt_r <= 0;
        valid_r <= 0;
        o_1D_r <= 0;
    end
    else
    begin
        cnt_r <= cnt_w;
        valid_r <= valid_w;
        o_1D_r <= o_1D_w;
    end
end

//================
// Combinational
//================
always @(*)
begin
    //------------
    // default
    //------------
    cnt_w = 1'b0;
    valid_w = 1'b0;
    o_1D_w = o_1D_r;

    //------------
    // main code
    //------------
    if (i_valid)
    begin
        valid_w = 1'b1;
        cnt_w = i_cnt;
        for (i = 0; i < 16; i = i + 1)
        begin
            if (i_1D[(i+1)*I_LEN-1 -: I_LEN] >= {O_LEN{1'b1}})  //飽和
                o_1D_w[(i+1)*O_LEN-1 -: O_LEN] = {O_LEN{1'b1}};
            else
                o_1D_w[(i+1)*O_LEN-1 -: O_LEN] = i_1D[(i+1)*I_LEN-1 -: I_LEN] & {O_LEN{1'b1}};
        end
    end
end

endmodule

