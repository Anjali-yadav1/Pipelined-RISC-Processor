// =====================================================
// Module      : data_memory.v
// Description : Data Memory for MEM stage of 5-stage
//               pipelined RISC processor.
//               Supports LW (read) and SW (write).
//               Synchronous write, asynchronous read.
// Author      : Anjali
// =====================================================

module data_memory (
    input  wire        clk,
    input  wire         mem_read,
    input  wire         mem_write,
    input  wire [31:0]  address,
    input  wire [31:0]  write_data,
    output wire [31:0]  read_data
);

    // -------------------------------------------------
    // Memory array: 256 words x 32 bits = 1KB
    // Word-addressable internally, byte-addressed
    // externally (lower 2 bits of address are dropped).
    // -------------------------------------------------
    reg [31:0] mem [0:255];

    // Word index derived from byte address.
    // address[9:2] gives 8 bits -> 256 word depth.
    wire [7:0] word_addr = address[9:2];

    // -------------------------------------------------
    // Synchronous Write
    // Data is written on the rising edge of the clock
    // only when mem_write is asserted (SW instruction).
    // -------------------------------------------------
    always @(posedge clk) begin
        if (mem_write) begin
            mem[word_addr] <= write_data;
        end
    end

    // -------------------------------------------------
    // Asynchronous (combinational) Read
    // Data appears immediately on the read_data bus
    // when mem_read is asserted (LW instruction).
    // Reading with mem_read de-asserted returns 0,
    // keeping the MEM/WB register clean for non-load
    // instructions.
    // -------------------------------------------------
    assign read_data = mem_read ? mem[word_addr] : 32'b0;

    // -------------------------------------------------
    // Memory initialization from hex file (optional).
    // Lets sample programs pre-load known data values
    // to test LW without depending on prior SW.
    // -------------------------------------------------
    initial begin
        integer i;
        for (i = 0; i < 256; i = i + 1)
            mem[i] = 32'b0;
        // Uncomment and point to a data file when needed:
        // $readmemh("examples/data_init.mem", mem);
    end

endmodule