// =====================================================
// Module      : if_id.v
// Description : IF/ID Pipeline Register.
//               Latches PC+4 and fetched instruction
//               between IF and ID stages.
//               Supports stall (freeze) and flush (bubble).
// Author      : Anjali
// =====================================================

module if_id (
    input  wire        clk,
    input  wire        rst,
    input  wire        stall,          // freeze contents (load-use hazard)
    input  wire        flush,          // insert NOP (branch taken)

    input  wire [31:0] pc_plus4_in,
    input  wire [31:0] instruction_in,

    output reg  [31:0] pc_plus4_out,
    output reg  [31:0] instruction_out
);

    always @(posedge clk) begin
        if (rst) begin
            pc_plus4_out    <= 32'b0;
            instruction_out <= 32'b0;
        end
        else if (flush) begin
            // Branch taken: kill the wrong-path instruction
            // that was fetched. Flush has priority over stall.
            pc_plus4_out    <= 32'b0;
            instruction_out <= 32'b0;   // NOP
        end
        else if (stall) begin
            // Load-use hazard: hold current values, do not
            // latch new IF output. Re-presents same
            // instruction to ID next cycle.
            pc_plus4_out    <= pc_plus4_out;
            instruction_out <= instruction_out;
        end
        else begin
            // Normal operation
            pc_plus4_out    <= pc_plus4_in;
            instruction_out <= instruction_in;
        end
    end

endmodule