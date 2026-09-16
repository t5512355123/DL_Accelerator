module tb_sm (
       );
parameter M           = 4;
parameter N           = 4;
parameter I_LEN      = 8;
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
reg flag, flag2;

SOFTMAX softmax_inst (
            .clk(clk),
            .rst(rst),
            .i_1D(i_1D),
            .i_valid(i_valid),
            .o_1D(o_1D),
            .o_valid(o_valid)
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

    #30;
    i_1D = {
             8'd103, 8'd102, 8'd101, 8'd100, 8'd53, 8'd52, 8'd51, 8'd50, 8'd249, 8'd255, 8'd255, 8'd255, 8'd23, 8'd24, 8'd8, 8'd2
         };
    i_valid = 1;
    o_golden = {
                 8'd137, 8'd68, 8'd34, 8'd17, 8'd137, 8'd68, 8'd34, 8'd17, 8'd1, 8'd85, 8'd85, 8'd85, 8'd85, 8'd171, 8'd0, 8'd0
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
            if (o_1D === o_golden)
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
                    $display("Index %0d: Expected %0d, Got %0d", j, o_golden[O_LEN*(M*N - j)-1 -: O_LEN],  o_1D[O_LEN*(M*N - j)-1 -: O_LEN]);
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
