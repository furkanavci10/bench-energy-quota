`timescale 1ns/1ps
module bench_source;
    reg clk=0, half_start=0, emergency=0, acknowledge=0;
    reg [5:0] slot=0, ack_slot=0;
    reg [2:0] legal_mask=0;
    integer beat, mode, periods=0;
    always #5 clk=~clk;
    initial begin
        if (!$value$plusargs("case=%d",mode)) $finish_and_return(1);
        $dumpfile("build/source.vcd");
        $dumpvars(1,bench_source);
        for (beat=0;beat<1000;beat=beat+1) begin
            @(negedge clk);
            half_start=beat%320==0;
            if (half_start) begin
                slot=periods;
                legal_mask=slot==0 ? 3'b011 : (mode==1?3'b001:3'b010);
                periods=periods+1;
            end
            acknowledge=beat%320==7 || (mode==2 && beat==12);
            ack_slot=(mode==2 && beat==327) ? 6'd0:slot;
            emergency=mode==3 && beat==31;
        end
        if (periods!=4) $finish_and_return(2);
        $display("case=%0d edges=%0d initial_two_eligible=011 following_mask=%b",
                 mode,periods,legal_mask);
        $finish;
    end
endmodule
