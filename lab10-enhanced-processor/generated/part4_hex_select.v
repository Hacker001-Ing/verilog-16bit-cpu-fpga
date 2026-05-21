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
        mem[8'h00] = 16'h0A07;
        mem[8'h01] = 16'h1E0C;
        mem[8'h02] = 16'h3420;
        mem[8'h03] = 16'h161B;
        mem[8'h04] = 16'h3830;
        mem[8'h05] = 16'h8004;
        mem[8'h06] = 16'hD007;
        mem[8'h07] = 16'h4400;
        mem[8'h08] = 16'h4600;
        mem[8'h09] = 16'h8003;
        mem[8'h0A] = 16'hA002;
        mem[8'h0B] = 16'h1E02;
        mem[8'h0C] = 16'h1000;
        mem[8'h0D] = 16'h3220;
        mem[8'h0E] = 16'hA001;
        mem[8'h0F] = 16'h5201;
        mem[8'h10] = 16'hA001;
        mem[8'h11] = 16'h5201;
        mem[8'h12] = 16'hA001;
        mem[8'h13] = 16'h5201;
        mem[8'h14] = 16'hA001;
        mem[8'h15] = 16'h5201;
        mem[8'h16] = 16'hA001;
        mem[8'h17] = 16'h5201;
        mem[8'h18] = 16'hA001;
        mem[8'h19] = 16'h5A01;
        mem[8'h1A] = 16'h0E05;
        mem[8'h1B] = 16'h003F;
        mem[8'h1C] = 16'h0006;
        mem[8'h1D] = 16'h005B;
        mem[8'h1E] = 16'h004F;
        mem[8'h1F] = 16'h0066;
        mem[8'h20] = 16'h006D;
    end

    always @(posedge clock) begin
        if (wren) mem[address] <= data;
    end

    assign q = mem[address];
endmodule
