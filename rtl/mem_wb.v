// =====================================================
// Module      : mem_wb.v
// Description : MEM/WB Pipeline Register.
//               Latches the write-back value and control
//               signals between MEM and WB stages. This is
//               the final pipeline register - its outputs
//               drive the Register File write port directly.
// Author      : Anjali
// =====================================================

module mem_wb (
    input  wire        clk,
    input  wire        rst,

    // ---- Control signals in ----
    input  wire         reg_write_in,
    input  wire         mem_to_reg_in,

    // ---- Datapath values in ----
    input  wire [31:0]  mem_read_data_in,
    input  wire [31:0]  alu_result_in,
    input  wire [4:0]   write_reg_addr_in,

    // ---- Control signals out ----
    output reg          reg_write_out,
    output reg          mem_to_reg_out,

    // ---- Datapath values out ----
    output reg [31:0]   mem_read_data_out,
    output reg [31:0]   alu_result_out,
    output reg [4:0]    write_reg_addr_out
);

    always @(posedge clk) begin
        if (rst) begin
            reg_write_out      <= 1'b0;
            mem_to_reg_out     <= 1'b0;

            mem_read_data_out  <= 32'b0;
            alu_result_out     <= 32'b0;
            write_reg_addr_out <= 5'b0;
        end
        else begin
            reg_write_out      <= reg_write_in;
            mem_to_reg_out     <= mem_to_reg_in;

            mem_read_data_out  <= mem_read_data_in;
            alu_result_out     <= alu_result_in;
            write_reg_addr_out <= write_reg_addr_in;
        end
    end

endmodule