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
        mem[8'h02] = 16'h1000;
        mem[8'h03] = 16'hA003;
        mem[8'h04] = 16'h8204;
        mem[8'h05] = 16'hD3FF;
        mem[8'h06] = 16'h5201;
        mem[8'h07] = 16'h15FF;
        mem[8'h08] = 16'h7401;
        mem[8'h09] = 16'hF408;
        mem[8'h0A] = 16'h7201;
        mem[8'h0B] = 16'hF407;
        mem[8'h0C] = 16'h5001;
        mem[8'h0D] = 16'hF603;
        mem[8'h0E] = 16'hF002;
    end

    always @(posedge clock) begin
        if (wren) mem[address] <= data;
    end

    assign q = mem[address];
endmodule
