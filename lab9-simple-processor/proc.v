module proc(
    input  [15:0] DIN,
    input         Resetn,
    input         Clock,
    input         Run,
    output reg    Done
);
    // State encoding
    localparam T0 = 2'b00,
               T1 = 2'b01,
               T2 = 2'b10,
               T3 = 2'b11;

    // Opcodes
    localparam mv  = 3'b000,
               mvt = 3'b001,
               add = 3'b010,
               sub = 3'b011;

    // Bus selectors
    localparam Sel_R0 = 4'b0000,
               Sel_R1 = 4'b0001,
               Sel_R2 = 4'b0010,
               Sel_R3 = 4'b0011,
               Sel_R4 = 4'b0100,
               Sel_R5 = 4'b0101,
               Sel_R6 = 4'b0110,
               Sel_R7 = 4'b0111,
               Sel_G  = 4'b1000,
               Sel_D  = 4'b1001,
               Sel_D8 = 4'b1010;

    reg  [1:0] Tstep_D, Tstep_Q;
    reg        IRin, Ain, Gin, AddSub;
    reg  [3:0] Sel;
    reg  [7:0] Rin;
    wire [7:0] Xreg;

    reg  [15:0] BusWires;
    wire [15:0] Sum;
    wire [15:0] Gout;

    wire [2:0] III;
    wire       IMM;
    wire [2:0] rX, rY;

    wire [15:0] R0, R1, R2, R3, R4, R5, R6, R7;
    wire [15:0] A;
    wire [15:0] G;
    wire [15:0] IR;

    assign III = IR[15:13];
    assign IMM = IR[12];
    assign rX  = IR[11:9];
    assign rY  = IR[2:0];

    dec3to8 decX (.W(rX), .En(1'b1), .Y(Xreg));

    // ALU
    assign Sum = AddSub ? (A - BusWires) : (A + BusWires);
    assign Gout = G;

    // Control FSM state table
    always @(*) begin
        case (Tstep_Q)
            T0: begin
                if (!Run)
                    Tstep_D = T0;
                else
                    Tstep_D = T1;
            end
            T1: begin
                if (Done)
                    Tstep_D = T0;
                else
                    Tstep_D = T2;
            end
            T2: begin
                if (Done)
                    Tstep_D = T0;
                else
                    Tstep_D = T3;
            end
            T3: begin
                Tstep_D = T0;
            end
            default: Tstep_D = T0;
        endcase
    end

    // Control FSM outputs
    always @(*) begin
        Done   = 1'b0;
        IRin   = 1'b0;
        Ain    = 1'b0;
        Gin    = 1'b0;
        AddSub = 1'b0;
        Rin    = 8'b00000000;
        Sel    = Sel_R0;

        case (Tstep_Q)
            T0: begin
                IRin = 1'b1;
            end

            T1: begin
                case (III)
                    mv: begin
                        Sel  = IMM ? Sel_D : {1'b0, rY};
                        Rin  = Xreg;
                        Done = 1'b1;
                    end

                    mvt: begin
                        Sel  = Sel_D8;
                        Rin  = Xreg;
                        Done = 1'b1;
                    end

                    add, sub: begin
                        Sel = {1'b0, rX};
                        Ain = 1'b1;
                    end

                    default: begin
                        Done = 1'b1;
                    end
                endcase
            end

            T2: begin
                case (III)
                    add: begin
                        Sel    = IMM ? Sel_D : {1'b0, rY};
                        AddSub = 1'b0;
                        Gin    = 1'b1;
                    end

                    sub: begin
                        Sel    = IMM ? Sel_D : {1'b0, rY};
                        AddSub = 1'b1;
                        Gin    = 1'b1;
                    end

                    default: begin
                        Done = 1'b1;
                    end
                endcase
            end

            T3: begin
                case (III)
                    add, sub: begin
                        Sel  = Sel_G;
                        Rin  = Xreg;
                        Done = 1'b1;
                    end

                    default: begin
                        Done = 1'b1;
                    end
                endcase
            end

            default: begin
                Done = 1'b0;
            end
        endcase
    end

    // Control FSM flip-flops
    always @(posedge Clock or negedge Resetn) begin
        if (!Resetn)
            Tstep_Q <= T0;
        else
            Tstep_Q <= Tstep_D;
    end

    // Processor registers
    regn reg_0 (.R(BusWires), .Rin(Rin[0]), .Clock(Clock), .Q(R0));
    regn reg_1 (.R(BusWires), .Rin(Rin[1]), .Clock(Clock), .Q(R1));
    regn reg_2 (.R(BusWires), .Rin(Rin[2]), .Clock(Clock), .Q(R2));
    regn reg_3 (.R(BusWires), .Rin(Rin[3]), .Clock(Clock), .Q(R3));
    regn reg_4 (.R(BusWires), .Rin(Rin[4]), .Clock(Clock), .Q(R4));
    regn reg_5 (.R(BusWires), .Rin(Rin[5]), .Clock(Clock), .Q(R5));
    regn reg_6 (.R(BusWires), .Rin(Rin[6]), .Clock(Clock), .Q(R6));
    regn reg_7 (.R(BusWires), .Rin(Rin[7]), .Clock(Clock), .Q(R7));

    regn reg_A  (.R(BusWires), .Rin(Ain),  .Clock(Clock), .Q(A));
    regn reg_G  (.R(Sum),      .Rin(Gin),  .Clock(Clock), .Q(G));
    regn reg_IR (.R(DIN),      .Rin(IRin), .Clock(Clock), .Q(IR));

    // Internal processor bus
    always @(*) begin
        case (Sel)
            Sel_R0: BusWires = R0;
            Sel_R1: BusWires = R1;
            Sel_R2: BusWires = R2;
            Sel_R3: BusWires = R3;
            Sel_R4: BusWires = R4;
            Sel_R5: BusWires = R5;
            Sel_R6: BusWires = R6;
            Sel_R7: BusWires = R7;
            Sel_G:  BusWires = Gout;
            Sel_D:  BusWires = {7'b0000000, IR[8:0]};
            Sel_D8: BusWires = {IR[7:0], 8'b00000000};
            default: BusWires = 16'hxxxx;
        endcase
    end
endmodule

module regn(
    input      [15:0] R,
    input             Rin,
    input             Clock,
    output reg [15:0] Q
);
    always @(posedge Clock) begin
        if (Rin)
            Q <= R;
    end
endmodule

module dec3to8(
    input      [2:0] W,
    input            En,
    output reg [7:0] Y
);
    always @(*) begin
        if (!En)
            Y = 8'b00000000;
        else begin
            case (W)
                3'b000: Y = 8'b00000001;
                3'b001: Y = 8'b00000010;
                3'b010: Y = 8'b00000100;
                3'b011: Y = 8'b00001000;
                3'b100: Y = 8'b00010000;
                3'b101: Y = 8'b00100000;
                3'b110: Y = 8'b01000000;
                3'b111: Y = 8'b10000000;
                default: Y = 8'b00000000;
            endcase
        end
    end
endmodule
