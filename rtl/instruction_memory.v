// =============================================================
// Module      : instruction_memory.v
// Description : Read-only instruction memory for IF stage
// Author      : [Your Name]
// =============================================================
// Word-addressable ROM, byte-addressed from outside (PC).
// Loaded at simulation start from a .mem hex file using
// $readmemh. Read is combinational so the fetched instruction
// is available within the same cycle the PC is presented,
// and gets captured into IF/ID on the next clock edge.
// =============================================================

module instruction_memory #(
    parameter MEM_DEPTH = 256   // number of 32-bit words
) (
    input  wire [31:0] addr,
    output wire [31:0] instruction
);

    // -----------------------------------------------------------
    // Memory array: 256 words x 32 bits = 1KB instruction memory
    // -----------------------------------------------------------
    reg [31:0] mem [0:MEM_DEPTH-1];

    // -----------------------------------------------------------
    // Preload program from hex file at simulation start.
    // File path is relative to where the simulator is invoked
    // (we run sims from the project root, so this points into
    // examples/).
    // -----------------------------------------------------------
    initial begin
        $readmemh("examples/arithmetic.mem", mem);
    end

    // -----------------------------------------------------------
    // Combinational read: convert byte address to word index
    // by dropping the lower 2 bits (addr / 4).
    // -----------------------------------------------------------
    assign instruction = mem[addr[31:2]];

endmodule