module contatore(
    out,
    clock, reset_
);
    output [2:0] out;
    input clock, reset_;

    reg [2:0] OUT;
    assign out = OUT;

    always @(reset_ == 0) begin
        OUT <= 0;
    end

    // migliora la chiarezza della descrizione della RC
    wire [2:0] out_next;
    assign #1 out_next = OUT + 1; // #1 effettivamente il tempo della rete combinatoria "incrementatore"

    always @(posedge clock) if(reset_ == 1) #3 begin
        OUT <= OUT + 1;
    end
endmodule