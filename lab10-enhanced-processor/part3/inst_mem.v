module inst_mem(address, clock, data, wren, q);
    input      [7:0]  address;
    input             clock;
    input      [15:0] data;
    input             wren;
    output     [15:0] q;

    reg [15:0] mem [0:255];
    integer i;
    initial begin
        for (i = 0; i < 256; i = i + 1) mem[i] = 16'h0000;
        mem[8'h00] = 16'h3610;
        mem[8'h01] = 16'h3830;
        mem[8'h02] = 16'h8004;
        mem[8'h03] = 16'hA003;
        mem[8'h04] = 16'h1E02;
    end

    always @(posedge clock) begin
        if (wren) mem[address] <= data;
    end

    assign q = mem[address];
endmodule
