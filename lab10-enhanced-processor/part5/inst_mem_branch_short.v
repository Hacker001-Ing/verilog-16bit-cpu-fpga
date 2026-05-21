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
        mem[8'h00] = 16'h1002;
        mem[8'h01] = 16'h7001;
        mem[8'h02] = 16'hF401;
        mem[8'h03] = 16'hF205;
        mem[8'h04] = 16'h1E0D;
        mem[8'h05] = 16'h30FF;
        mem[8'h06] = 16'h50FF;
        mem[8'h07] = 16'hF609;
        mem[8'h08] = 16'h1E0D;
        mem[8'h09] = 16'h5001;
        mem[8'h0A] = 16'hF80C;
        mem[8'h0B] = 16'h1E0D;
        mem[8'h0C] = 16'hF000;
        mem[8'h0D] = 16'h1E0D;
    end

    always @(posedge clock) begin
        if (wren) mem[address] <= data;
    end

    assign q = mem[address];
endmodule
