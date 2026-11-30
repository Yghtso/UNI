module ABC(
    clock, reset_,
    rfd_x, dav_x, x,
    rfd_y, dav_y, y,
    out
);

    parameter N = 8;
    input clock, reset_;
    output out;

    // primo produttore (dav_x attivo basso)
    input dav_x;
    input [N-1:0] x;
    output rfd_x;

    // secondo produttore (dav_y attivo basso)
    input dav_y;
    input [N-1:0] y;
    output rfd_y;

    // registro di stato
    parameter
        S0 = 2'B00, // aspetto che entrambi i dati siano pronti, poi campiono z = max(x,y)
        S1 = 2'B01, // tengo out a 1 per z cicli di clock
        S2 = 2'B10; // aspetto che entrambi i produttori chiudano l'handshake (dav a 1)
    reg [1:0] STAR;

    // registri operativi
    reg OUTR;
    reg RFD;            // unico registro: i due rfd hanno sempre lo stesso valore
    reg [N-1:0] COUNTR;

    // collegamento uscite ai registri
    assign out   = OUTR;
    assign rfd_x = RFD;
    assign rfd_y = RFD;

    // rete combinatoria MAX
    wire [N-1:0] z;
    MAX max (
        .x(x), .y(y),
        .z(z)
    );

    // reset
    always @(reset_ == 0) #1 begin
        STAR   <= S0;
        OUTR   <= 1'B0;
        RFD    <= 1'B1;
        COUNTR <= {N{1'B0}};
    end

    always @(posedge clock) if (reset_ == 1) #3
        case (STAR)
            S0: begin
                    RFD    <= 1;
                    OUTR   <= 0;
                    COUNTR <= z;
                    STAR   <= (dav_x == 0 && dav_y == 0) ? S1 : S0;
                end
            S1: begin
                    RFD    <= 0;
                    OUTR   <= 1;
                    COUNTR <= COUNTR - 1;
                    STAR   <= (COUNTR == 1) ? S2 : S1;
                end
            S2: begin
                    RFD    <= 0;
                    OUTR   <= 0;
                    STAR   <= (dav_x == 1 && dav_y == 1) ? S0 : S2;
                end
        endcase

endmodule

// rete combinatoria MAX: z = max(x, y), naturali su N bit
module MAX(
    x, y,
    z
);
    parameter N = 8;

    input [N-1:0] x, y;
    output [N-1:0] z;

    wire less;
    comparatore comp (
        .x(x), .y(y),
        .min(less)
    );

    assign #1 z = less ? y : x;

endmodule

// less = 1 se x < y
module comparatore(
    x, y,
    min
);
    parameter N = 8;

    input [N-1:0] x, y;
    output min;

    assign #1 min = x < y ? 1 : 0;

endmodule
