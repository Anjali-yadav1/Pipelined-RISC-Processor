// =============================================================
// Module      : alu_control.v
// Description : Decodes ALUOp + funct fields into ALU opcode
// Author      : [Your Name]
// =============================================================
// Two-level decode (standard RISC pipeline design):
//   Control Unit  -> alu_op (coarse: mem / branch / R-type / I-type)
//   ALU Control   -> alu_control (fine: exact ALU operation)
// Purely combinational.
// =============================================================

module alu_control (
    input  wire [1:0] alu_op,
    input  wire [2:0] funct3,
    input  wire       funct7_bit5,
    output reg  [3:0] alu_control
);

    // -----------------------------------------------------------
    // Must match localparams in alu.v exactly
    // -----------------------------------------------------------
    localparam ALU_ADD = 4'b0000;
    localparam ALU_SUB = 4'b0001;
    localparam ALU_AND = 4'b0010;
    localparam ALU_OR  = 4'b0011;
    localparam ALU_XOR = 4'b0100;
    localparam ALU_SLT = 4'b0101;

    // -----------------------------------------------------------
    // ALUOp coarse classes (must match control_unit.v)
    // -----------------------------------------------------------
    localparam OP_MEM    = 2'b00; // LW / SW  -> ADD
    localparam OP_BRANCH = 2'b01; // BEQ / BNE -> SUB
    localparam OP_RTYPE  = 2'b10; // R-type    -> decode funct3/funct7
    localparam OP_ITYPE  = 2'b11; // I-type ALU -> decode funct3 only

    always @(*) begin
        case (alu_op)

            OP_MEM: begin
                alu_control = ALU_ADD;
            end

            OP_BRANCH: begin
                alu_control = ALU_SUB;
            end

            OP_RTYPE: begin
                case (funct3)
                    3'b000: alu_control = funct7_bit5 ? ALU_SUB : ALU_ADD; // ADD/SUB
                    3'b111: alu_control = ALU_AND;                        // AND
                    3'b110: alu_control = ALU_OR;                         // OR
                    3'b100: alu_control = ALU_XOR;                        // XOR
                    3'b010: alu_control = ALU_SLT;                        // SLT
                    default: alu_control = ALU_ADD;                       // safe fallback
                endcase
            end

            OP_ITYPE: begin
                case (funct3)
                    3'b000: alu_control = ALU_ADD;  // ADDI
                    3'b111: alu_control = ALU_AND;  // ANDI
                    3'b110: alu_control = ALU_OR;   // ORI
                    default: alu_control = ALU_ADD; // safe fallback
                endcase
            end

            default: alu_control = ALU_ADD;

        endcase
    end

endmodule