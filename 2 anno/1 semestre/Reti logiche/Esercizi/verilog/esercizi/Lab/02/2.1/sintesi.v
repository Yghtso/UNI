// Registri operativi e mu-operazioni:
//   RFD:    S0: RFD<=1            S1,S2: RFD<=0                  -> RFD<=~b0
//   OUTR:   S0,S2: OUTR<=0        S1: OUTR<=1                    -> OUTR<=b1
//   COUNTR: S0: COUNTR<=z   S1: COUNTR<=COUNTR-1   S2: COUNTR<=COUNTR  (3 vie)
//
//   STAR  b1 b0
//   S0     0  0
//   S1     1  1
//   S2     0  1
//
// Variabili di condizionamento (tre condizioni indipendenti):
//   c0 = 1 se dav_x==0 && dav_y==0   (guida il mu-salto in S0)
//   c1 = 1 se COUNTR==1             (guida il mu-salto in S1)
//   c2 = 1 se dav_x==1 && dav_y==1   (guida il mu-salto in S2)

module ABC(
    clock, reset_,
    rfd_x, dav_x, x,
    rfd_y, dav_y, y,
    out
);
    parameter N = 8;
    input clock, reset_;
    output out;

    input dav_x;            // attivo basso
    input [N-1:0] x;
    output rfd_x;

    input dav_y;            // attivo basso
    input [N-1:0] y;
    output rfd_y;

    wire b1, b0;
    wire c2, c1, c0;

    Parte_Operativa PO(
        .clock(clock), .reset_(reset_),
        .rfd_x(rfd_x), .dav_x(dav_x), .x(x),
        .rfd_y(rfd_y), .dav_y(dav_y), .y(y),
        .out(out),
        .b1(b1), .b0(b0),
        .c2(c2), .c1(c1), .c0(c0)
    );

    Parte_Controllo PC(
        .clock(clock), .reset_(reset_),
        .b1(b1), .b0(b0),
        .c2(c2), .c1(c1), .c0(c0)
    );
endmodule

//-----------------------------------------------------------------
module Parte_Operativa(
    clock, reset_,
    rfd_x, dav_x, x,
    rfd_y, dav_y, y,
    out,
    b1, b0,
    c2, c1, c0
);
    parameter N = 8;
    input clock, reset_;
    input dav_x, dav_y;
    input [N-1:0] x, y;
    output rfd_x, rfd_y, out;
    input b1, b0;
    output c2, c1, c0;

    reg RFD;
    reg OUTR;
    reg [N-1:0] COUNTR;

    assign rfd_x = RFD;
    assign rfd_y = RFD;
    assign out   = OUTR;

    // rete combinatoria MAX
    wire [N-1:0] z;
    MAX max (
        .x(x), .y(y),
        .z(z)
    );

    // rete combinatoria di condizionamento
    assign c0 = ~dav_x & ~dav_y;
    assign c1 = (COUNTR == 1) ? 1 : 0;
    assign c2 = dav_x & dav_y;

    // Registro RFD
    always @(reset_ == 0) #1 RFD <= 1;
    always @(posedge clock) if (reset_ == 1) #3 RFD <= ~b0;

    // Registro OUTR
    always @(reset_ == 0) #1 OUTR <= 0;
    always @(posedge clock) if (reset_ == 1) #3 OUTR <= b1;

    // Registro COUNTR
    always @(reset_ == 0) #1 COUNTR <= {N{1'B0}};
    always @(posedge clock) if (reset_ == 1) #3
        casex ({b1, b0})
            'B?0: COUNTR <= z;
            'B11: COUNTR <= COUNTR - 1;
            'B01: COUNTR <= COUNTR;
        endcase
endmodule

//-----------------------------------------------------------------
// Codifica delle variabili di condizionamento: c0 = 00, c1 = 01, c2 = 10.
//
// ROM (4 celle da 8 bit):
//
//   mu-addr  | mu-code | ceff | mu-addr T | mu-addr F
//            |  b1 b0  |      |           |
//   00 (S0)  |  0  0   |  00  |  01 (S1)  |  00 (S0)
//   01 (S1)  |  1  1   |  01  |  10 (S2)  |  01 (S1)
//   10 (S2)  |  0  1   |  10  |  00 (S0)  |  10 (S2)
//   11       |  -  -   |  --  |    --     |    --
//
module Parte_Controllo(
    clock, reset_,
    b1, b0,
    c2, c1, c0
);
    input clock, reset_;
    input c2, c1, c0;
    output b1, b0;

    reg [1:0] STAR;
    parameter S0 = 2'B00, S1 = 2'B01, S2 = 2'B10;

    assign {b1, b0} = (STAR == S0) ? 'B00 :
                      (STAR == S1) ? 'B11 :
                      (STAR == S2) ? 'B01 :
                      /*default*/    'BXX;

    always @(reset_ == 0) #1 STAR <= S0;
    always @(posedge clock) if (reset_ == 1) #3
        casex (STAR)
            S0: STAR <= (c0 == 1) ? S1 : S0;
            S1: STAR <= (c1 == 1) ? S2 : S1;
            S2: STAR <= (c2 == 1) ? S0 : S2;
        endcase
endmodule

//-----------------------------------------------------------------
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
