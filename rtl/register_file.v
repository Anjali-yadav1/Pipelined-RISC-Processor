// =============================================================
// Module      : register_file.v
// Description : 32x32-bit general purpose register file
// Author      : [Your Name]
// =============================================================
// - x0 is hardwired to zero (RISC-V convention)
// - Two combinational read ports (rs1, rs2)
// - One synchronous write port (rd), active on posedge clk
// - Write-first behavior: if the same register is being read
//   and written in the same cycle, the read port reflects the
//   new write value immediately. This is standard register-file
//   internal behavior and is separate from EX/MEM data forwarding
//   (which this project intentionally does NOT implement).
// =============================================================

module register_file (
    input  wire        clk,
    input  wire        rst,

    input  wire [4:0]  read_reg1,
    input  wire [4:0]  read_reg2,
    output wire [31:0] read_data1,
    output wire [31:0] read_data2,

    input  wire [4:0]  write_reg,
    input  wire [31:0] write_data,
    input  wire        reg_write
);

    // -----------------------------------------------------------
    // 32 general purpose registers, x0 - x31
    // -----------------------------------------------------------
    reg [31:0] regfile [0:31];

    // -----------------------------------------------------------
    // Synchronous write, x0 is never actually written
    // -----------------------------------------------------------
    integer i;
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                regfile[i] <= 32'd0;
        end
        else if (reg_write && (write_reg != 5'd0)) begin
            regfile[write_reg] <= write_data;
        end
    end

    // -----------------------------------------------------------
    // Combinational reads with write-first bypass on same reg
    // -----------------------------------------------------------
    assign read_data1 = (read_reg1 == 5'd0) ? 32'd0 :
                         (reg_write && (write_reg == read_reg1) && (write_reg != 5'd0)) ? write_data :
                         regfile[read_reg1];

    assign read_data2 = (read_reg2 == 5'd0) ? 32'd0 :
                         (reg_write && (write_reg == read_reg2) && (write_reg != 5'd0)) ? write_data :
                         regfile[read_reg2];

endmodule