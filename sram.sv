
module sram (
    input  logic       clk,
    input  logic       rst,
    input  logic       we,
    input  logic [3:0] addr,
    input  logic [7:0] din,
    output logic [7:0] dout
);

    // 16 locations, each 8 bits wide
    logic [7:0] mem [0:15];

    // Synchronous write
    always_ff @(posedge clk) begin
        if (!rst && we) begin
            mem[addr] <= din;
        end
    end

    // Asynchronous read
    always_comb begin
        if (rst || we) begin
            dout = 8'h00;
        end
        else begin
            dout = mem[addr];
        end
    end

endmodule
