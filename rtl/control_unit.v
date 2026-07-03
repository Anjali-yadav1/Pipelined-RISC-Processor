// =============================================================
// Module      : control_unit.v
// Description : Main instruction decoder for ID stage
// Author      : [Your Name]
// =============================================================
// Combinational decode of opcode (+funct3 for branch subtype)
// into the full set of high-level control signals used across
// EX, MEM, and WB stages.
// =============================================================

module control_unit (
    input  wire [6:0] opcode,
    input  wire [2:0] funct3,

    output reg reg_write,
    output reg mem_read,
    output reg mem_write,
    output reg mem_to_reg,
    output reg alu_src,
    output reg [1:0] alu_op,
    output reg branch,
    output reg branch_type   // 0 = BEQ, 1 = BNE
);

    // -----------------------------------------------------------
    // Supported opcodes (RISC-V RV32I subset)
    // -----------------------------------------------------------
    localparam OPC_RTYPE  = 7'b0110011;
    localparam OPC_ITYPE  = 7'b0010011;
    localparam OPC_LOAD   = 7'b0000011;
    localparam OPC_STORE  = 7'b0100011;
    localparam OPC_BRANCH = 7'b1100011;

    always @(*) begin
        // -------------------------------------------------------
        // Safe defaults (also acts as the NOP / unrecognized
        // opcode case - everything inert, nothing writes state)
        // -------------------------------------------------------
        reg_write   = 1'b0;
        mem_read    = 1'b0;
        mem_write   = 1'b0;
        mem_to_reg  = 1'b0;
        alu_src     = 1'b0;
        alu_op      = 2'b00;
        branch      = 1'b0;
        branch_type = 1'b0;

        case (opcode)

            OPC_RTYPE: begin
                reg_write  = 1'b1;
                alu_src    = 1'b0;   // operand2 = register
                mem_to_reg = 1'b0;   // WB data = ALU result
                alu_op     = 2'b10;  // R-type decode
            end

            OPC_ITYPE: begin
                reg_write  = 1'b1;
                alu_src    = 1'b1;   // operand2 = immediate
                mem_to_reg = 1'b0;
                alu_op     = 2'b11;  // I-type decode
            end

            OPC_LOAD: begin
                reg_write  = 1'b1;
                mem_read   = 1'b1;
                alu_src    = 1'b1;   // operand2 = immediate (offset)
                mem_to_reg = 1'b1;   // WB data = memory read data
                alu_op     = 2'b00;  // ADD for address calc
            end

            OPC_STORE: begin
                mem_write  = 1'b1;
                alu_src    = 1'b1;   // operand2 = immediate (offset)
                alu_op     = 2'b00;  // ADD for address calc
                // reg_write stays 0 - SW does not write a register
            end

            OPC_BRANCH: begin
                branch      = 1'b1;
                alu_src     = 1'b0;  // compare two registers
                alu_op      = 2'b01; // branch/SUB class
                branch_type = funct3[0]; // funct3: 000=BEQ, 001=BNE
                // reg_write stays 0 - branches do not write a register
            end

            default: begin
                // unrecognized opcode: everything stays at safe
                // defaults set above (acts like a NOP)
            end

        endcase
    end

endmodule