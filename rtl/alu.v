// =============================================================
// Module      : alu.v
// Description : Combinational ALU for EX stage
// Author      : [Your Name]
// =============================================================
// Performs arithmetic/logic operations selected by alu_control.
// Purely combinational - no clock, no state.
// Also used to compute LW/SW effective addresses (ADD operation).
// =============================================================

module alu (
    input  wire [31:0] alu_in1,
    input  wire [31:0] alu_in2,
    input  wire [3:0]  alu_control,
    output reg  [31:0] alu_result,
    output wire         zero
);

    // -----------------------------------------------------------
    // ALU operation codes (defined here for local readability;
    // alu_control.v is the module that actually decides which
    // code to drive based on instruction type + funct fields)
    // -----------------------------------------------------------
    localparam ALU_ADD = 4'b0000;
    localparam ALU_SUB = 4'b0001;
    localparam ALU_AND = 4'b0010;
    localparam ALU_OR  = 4'b0011;
    localparam ALU_XOR = 4'b0100;
    localparam ALU_SLT = 4'b0101;

    // -----------------------------------------------------------
    // Combinational operation select
    // -----------------------------------------------------------
    always @(*) begin
        case (alu_control)
            ALU_ADD: alu_result = alu_in1 + alu_in2;
            ALU_SUB: alu_result = alu_in1 - alu_in2;
            ALU_AND: alu_result = alu_in1 & alu_in2;
            ALU_OR : alu_result = alu_in1 | alu_in2;
            ALU_XOR: alu_result = alu_in1 ^ alu_in2;
            ALU_SLT: alu_result = ($signed(alu_in1) < $signed(alu_in2)) ? 32'd1 : 32'd0;
            default: alu_result = 32'd0;
        endcase
    end

    // -----------------------------------------------------------
    // Zero flag - asserted when result is all zeros.
    // Kept for generality / textbook completeness, though our
    // BEQ/BNE decision path uses a dedicated ID-stage comparator
    // (see docs/BranchHandling.md).
    // -----------------------------------------------------------
    assign zero = (alu_result == 32'd0);

endmodule