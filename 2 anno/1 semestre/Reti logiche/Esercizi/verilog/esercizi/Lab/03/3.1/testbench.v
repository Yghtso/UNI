module testbench();
    wire clock;
    reg reset_;
    wire [2:0] out;

    clock_generator clk( 
        .clk(clock) 
    );
    contatore c (
        .out(out),
        .clock(clock), .reset_(reset_)
    );

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars;
        
        reset_ = 0;
        #12;
        reset_ = 1;

        #1000;
        $finish();
    end
endmodule

// rete non sintetizzabile "initial" non ha nessun senso
module clock_generator(clk);
    output clk;

    reg CLK;
    assign clk = CLK;

    initial CLK = 0;
    always #5 CLK = ~CLK;

endmodule