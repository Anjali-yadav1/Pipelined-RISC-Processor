// =============================================================
// Module      : immediate_generator.v
// Description : Extracts and sign-extends instruction immediates
// Author      : [Your Name]
// =============================================================
// Supports I-type (ADDI/ANDI/ORI/LW), S-type (SW), and B-type
// (BEQ/BNE) immediate formats per RISC-V encoding.
// Purely combinational.
// =============================================================

module immediate_generator (
    input  wire [31:0] instruction,
    output reg  [31:0] imm_out
);

    // -----------------------------------------------------------
    // Local opcode field (just enough to classify immediate shape)
    // -----------------------------------------------------------
    wire [6:0] opcode = instruction[6:0];

    localparam OPC_ITYPE  = 7'b0010011; // ADDI/ANDI/ORI
    localparam OPC_LOAD   = 7'b0000011; // LW
    localparam OPC_STORE  = 7'b0100011; // SW
    localparam OPC_BRANCH = 7'b1100011; // BEQ/BNE

    always @(*) begin
        case (opcode)

            // ---------------------------------------------------
            // I-type: ADDI, ANDI, ORI, LW
            // imm[11:0] = instruction[31:20], sign-extended
            // ---------------------------------------------------
            OPC_ITYPE, OPC_LOAD: begin
                imm_out = {{20{instruction[31]}}, instruction[31:20]};
            end

            // ---------------------------------------------------
            // S-type: SW
            // imm[11:5] = instruction[31:25], imm[4:0] = instruction[11:7]
            // ---------------------------------------------------
            OPC_STORE: begin
                imm_out = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
            end

            // ---------------------------------------------------
            // B-type: BEQ, BNE
            // imm[12|10:5|4:1|11] shuffled per RISC-V spec, imm[0] = 0
            // ---------------------------------------------------
            OPC_BRANCH: begin
                imm_out = {{19{instruction[31]}}, instruction[31], instruction[7],
                           instruction[30:25], instruction[11:8], 1'b0};
            end

            // ---------------------------------------------------
            // Default: not used by our instruction subset, but
            // keep output defined rather than X
            // ---------------------------------------------------
            default: begin
                imm_out = 32'd0;
            end

        endcase
    end

endmodule