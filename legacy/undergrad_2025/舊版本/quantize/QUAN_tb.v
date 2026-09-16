module QUAN_tb (
       );

parameter M           = 8;
parameter N           = 8;
parameter I_LEN      = 40;
parameter O_LEN     = 8;
parameter CHUNK = 2;
parameter MAX_CYCLES = 100000;

reg clk;
reg rst;
reg [I_LEN*M*N-1 :0] i_1D;
reg i_valid;
wire [O_LEN*M*N-1 :0] o_1D;
wire o_valid;
reg [O_LEN*M*N-1 :0] o_golden;
reg [I_LEN*M-1 :0] o_scale_golden;
reg [I_LEN*M-1 :0] o_row_min_golden;
wire [I_LEN*M-1 :0] o_1D_scale;
wire [I_LEN*M-1 :0] o_1D_row_min;
reg flag, flag2;
reg [15:0] error_count;
wire [16*M*N-1 :0] o_trunc;
wire valid_trunc;

TRUNC #(
          .M(M),
          .N(N),
          .I_LEN(40),
          .O_LEN(16),
          .CHUNK(CHUNK)
      ) TRUNC_inst (
          .i_1D(i_1D),
          .i_valid(i_valid),
          .o_1D(o_trunc),
          .o_valid(valid_trunc) // Unused
      );


QUAN #(
         .M(M),
         .N(N),
         .I_LEN(16),
         .O_LEN(8),
         .CHUNK(CHUNK)
     ) QUAN_inst (
         .clk(clk),
         .rst(rst),
         .i_1D(o_trunc),
         .i_valid(valid_trunc),
         .o_1D(o_1D),
         .o_valid(o_valid),
         .o_1D_scale(o_1D_scale),
         .o_1D_row_min(o_1D_row_min)
     );

initial
begin
    clk = 0;
    forever
        #5 clk = ~clk;
end

initial
begin
    rst = 1;
    flag2 = 0;
    flag = 0;
    #11 rst = 0;
end


// Initialize inputs
initial
begin
    i_1D = 0;
    i_valid = 0;
    o_golden = 0;
    error_count = 0;

    #30;
    i_valid = 1;

    i_1D = {
             40'd541716251644, 40'd381444995646, 40'd6931341319, 40'd53972522814, 40'd360178442137, 40'd256133938218, 40'd232839972799, 40'd162229619285, 40'd213517183627, 40'd217714748040, 40'd153983148749, 40'd159008789720, 40'd435750329079, 40'd333240739303, 40'd541586003976, 40'd109783831284, 40'd190370954401, 40'd117925679228, 40'd287727061111, 40'd1720948224, 40'd382016658295, 40'd57434952896, 40'd49069464152, 40'd77576093776, 40'd449917744012, 40'd78106088096, 40'd273890667140, 40'd312692149087, 40'd414022801628, 40'd428157655802, 40'd134427204267, 40'd424722210251, 40'd70840513324, 40'd496594954243, 40'd226486404736, 40'd34235472337, 40'd39135087698, 40'd2253639557, 40'd542512692531, 40'd512666548401, 40'd321346634781, 40'd456025373125, 40'd274880737057, 40'd501187141004, 40'd442441318636, 40'd146339509962, 40'd513108107462, 40'd279899536610, 40'd35317705230, 40'd11387755941, 40'd91052202786, 40'd547000172932, 40'd175895299762, 40'd193856600367, 40'd304508961269, 40'd468679598268, 40'd169130424647, 40'd83336368532, 40'd245747120959, 40'd448113259038, 40'd524874405356, 40'd547576207422, 40'd94559003101, 40'd24325461267
         };

    o_golden = {
                 8'd0, 8'd212, 8'd255, 8'd97, 8'd255, 8'd214, 8'd4, 8'd156, 8'd255, 8'd132, 8'd117, 8'd214, 8'd102, 8'd0, 8'd220, 8'd87, 8'd57, 8'd0, 8'd156, 8'd174, 8'd181, 8'd255, 8'd179, 8'd62, 8'd255, 8'd0, 8'd242, 8'd90, 8'd112, 8'd13, 8'd13, 8'd120, 8'd128, 8'd193, 8'd72, 8'd255, 8'd0, 8'd243, 8'd220, 8'd214, 8'd106, 8'd252, 8'd0, 8'd217, 8'd181, 8'd169, 8'd62, 8'd255, 8'd107, 8'd95, 8'd92, 8'd66, 8'd71, 8'd255, 8'd0, 8'd32, 8'd127, 8'd0, 8'd129, 8'd197, 8'd240, 8'd243, 8'd255, 8'd4
             };

    o_scale_golden = {
                       16'd220, 16'd133, 16'd197, 16'd161, 16'd206, 16'd206, 16'd248, 16'd209
                   };

    o_row_min_golden = {
                         16'd1020, 16'd9703, 16'd4220, 16'd21152, 16'd3154, 16'd12065, 16'd501, 16'd4500
                     };














end
integer j;
initial
begin
    for (integer i = 0; i < MAX_CYCLES; i = i + 1)
    begin
        #10;
        if (o_valid == 1)
        begin
            #10;
            if (o_1D === o_golden && o_1D_scale === o_scale_golden && o_1D_row_min === o_row_min_golden)
            begin
                $display("=====================================");
                $display("=                                   =");
                $display("=                                   =");
                $display("=          Pass! 恭喜!              =");
                $display("=                                   =");
                $display("=                                   =");
                $display("=====================================");
            end
            else
            begin
                $display("Mismatch! Expected: %p, Got: %p", o_golden, o_1D);
                for (j = 0; j < M*N; j = j + 1)
                begin
                    $display("Index %0d: Expected %d, Got %d, pass_or_fail: %b", j, o_golden[O_LEN*(M*N - j)-1 -: O_LEN],  o_1D[O_LEN*(M*N - j)-1 -: O_LEN], (o_golden[O_LEN*(M*N - j)-1 -: O_LEN] === o_1D[O_LEN*(M*N - j)-1 -: O_LEN]));
                    if (o_golden[O_LEN*(M*N - j)-1 -: O_LEN] !== o_1D[O_LEN*(M*N - j)-1 -: O_LEN])
                        error_count = error_count + 1;
                end
                $display("Total Errors: %0d", error_count);
                $display("======================================");
                for (j = 0; j < M; j = j + 1)
                begin
                    $display("Scale Index %0d: Expected %d, Got %d", j, o_scale_golden[16*(M - j)-1 -: 16],  o_1D_scale[16*(M - j)-1 -: 16]);
                end
                $display("======================================");
                for (j = 0; j < M; j = j + 1)
                begin
                    $display("Row Min Index %0d: Expected %d, Got %d", j, o_row_min_golden[16*(M - j)-1 -: 16],  o_1D_row_min[16*(M - j)-1 -: 16]);
                end
            end
            #20;
            $finish;
        end
    end
    $display("Error: Testbench timed out after %d cycles", MAX_CYCLES);
    #20;
    $finish;
end

endmodule
