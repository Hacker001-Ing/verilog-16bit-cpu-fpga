`timescale 1ns/1ps

module part1_tb;
    reg  [15:0] DIN;
    reg         Resetn;
    reg         Clock;
    reg         Run;
    wire        Done;

    proc dut (
        .DIN(DIN),
        .Resetn(Resetn),
        .Clock(Clock),
        .Run(Run),
        .Done(Done)
    );

    initial Clock = 1'b0;
    always #10 Clock = ~Clock;

    task load_instruction;
        input [15:0] instr;
        begin
            @(negedge Clock);
            DIN = instr;
        end
    endtask

    task wait_done;
        begin
            wait (Done == 1'b1);
            @(posedge Clock);
        end
    endtask

    initial begin
        $dumpfile("part1_tb.vcd");
        $dumpvars(0, part1_tb);

        DIN    = 16'h0000;
        Resetn = 1'b0;
        Run    = 1'b0;

        repeat (2) @(posedge Clock);
        Resetn = 1'b1;
        Run    = 1'b1;

        load_instruction(16'h101C); // mv  r0, #28
        wait_done;

        load_instruction(16'h32FF); // mvt r1, #0xFF00
        wait_done;

        load_instruction(16'h52FF); // add r1, #0x00FF
        wait_done;

        load_instruction(16'h6200); // sub r1, r0
        wait_done;

        load_instruction(16'h5201); // add r1, #1
        wait_done;

        repeat (2) @(posedge Clock);
        $stop;
    end
endmodule
