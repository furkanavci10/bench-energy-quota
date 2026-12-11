`timescale 1ns/1ps
module settlement_reference_probe;
    reg clk=0;
    reg half_start=0, isolation_valid=0,meter_valid=0;
    reg [7:0] epoch=8'h8a, meter_epoch=8'h8a, hold_epoch=8'h89;
    reg [5:0] half_id=0,meter_half_id=0;
    reg [2:0] requested=1,isolation_accepted=0;
    reg full_energy=0, emergency=0;
    reg audit_valid=0,audit_ready=1;
    reg [23:0] old_report=24'h893f4b;
    integer mode,tick, old_late=-1,next_request=-1,held=0, accepted=0;
    always #5 clk=~clk;
    always @(posedge clk) begin
        if(audit_valid && !audit_ready) begin
            held=held+1;
            if(hold_epoch!=8'h89 || old_report!==24'h893f4b) $finish_and_return(2);
        end
        if(meter_valid && meter_epoch==8'h8a && epoch==8'h8b) old_late=tick-1;
        if(half_start && epoch==8'h8b && next_request<0) next_request=tick-1;
        if(isolation_valid && isolation_accepted!=0) accepted=accepted+1;
    end
    initial begin
        if(!$value$plusargs("settle_case=%d",mode)) $finish_and_return(1);
        $dumpfile("build/settle.vcd");
        $dumpvars(1,settlement_reference_probe);
        for(tick=0;tick<390;tick=tick+1) begin
            @(negedge clk);
            epoch=tick<320?8'h8a:8'h8b;
            half_id=tick<320?6'd63:0;
            half_start=tick==0 || tick==320;
            requested=tick<320?1:2;
            isolation_valid=tick==7 || tick==327;
            isolation_accepted=(mode==3 && tick==7)?0:requested;
            meter_valid=tick==(mode==1?338:343);
            meter_epoch=8'h8a;
            meter_half_id=63;
            full_energy=mode==1;
            emergency=mode==2 && tick==41;
            audit_valid=tick>=324 && tick<=355;
            audit_ready=tick<324 || tick>=340;
        end
        if(accepted!=(mode==3?1:2) || next_request!=320 || old_late!=(mode==1?338:343)
           || held!=16)
            $finish_and_return(3);
        $display("settle case=%0d next_window_open=%0d old_meter_receipt=%0d accepted=%0d audit_held=%0d old_window=%02x current=%02x",
                 mode,next_request,old_late,accepted,held,hold_epoch,epoch);
        $finish;
    end
endmodule
