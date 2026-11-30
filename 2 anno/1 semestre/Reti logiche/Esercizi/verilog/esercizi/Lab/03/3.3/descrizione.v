module ABC(
    a, b, clock, reset_, dav_,
    p, rfd
); 
    input [3:0] a,b;
    input dav_;
    output rfd;

    output [5:0] p;
    input clock, reset_;
    
    reg [5:0] P;
    assign p = P;

    reg RFD;
    assign rfd = RFD;

    // 1. a riposo: dav_ a 1, rfd a 1
    // 2. comincia il produttore: dav_ a 0, dato valido
    // 3. il consumatore legge il dato
    // 4. ACK del consumatore: rfd a 0. Dato letto puo essere invalidato
    // 5. Reset del produttore: dav_ a 1
    // 6. Reset del consumatore: rfd a 1

    reg [3:0] A, B;

    // parto con dimensione grande tanto gli assegnamenti sono estesi ai bit del registro
    // invece con 
    reg [3:0]STAR;
    localparam 
        S0 = 0,
        S1 = 1,
        S2 = 2,
        S3 = 3,
        S4 = 4,
        S5 = 5;
    
    wire [5:0] p_result;
    assign #1 p_result = (A + B) * 2; // RC interna (descrizione)

    always @(reset_ == 0) begin
        P <= 0;
        RFD <= 1;
        STAR <= S0;
    end

    always @(posedge clock) if(reset_ == 1) #3 begin
        casex (STAR)
            S0: begin
                STAR <= (dav_ == 0) ? S1 : S0;
            end
            S1: begin 
                A <= a;
                B <= b;
                RFD <= 0;
                STAR <= S2;
            end
            S2: begin 
                STAR <= (dav_ == 1) ? S3 : S2;
            end
            S3: begin
                RFD <= 1;
                P <= p_result;
            end
        endcase 
    end 

endmodule