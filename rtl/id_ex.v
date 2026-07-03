// =====================================================
// Module      : id_ex.v
// Description : ID/EX Pipeline Register.
//               Latches control signals and datapath
//               values between ID and EX stages.
//               Supports flush (bubble insertion) for
//               load-use hazard stalls.
// Author      : Anjali
// =====================================================

module id_ex (
    input  wire        clk,
    input  wire        rst,
    input  wire        flush,      // bubble insertion (load-use hazard)

    // ---- Control signals in ----
    input  wire         reg_write_in,
    input  wire         mem_to_reg_in,
    input  wire         mem_read_in,
    input  wire         mem_write_in,
    input  wire         branch_in,
    input  wire  [1:0]  alu_op_in,
    input  wire         alu_src_in,
    input  wire         reg_dst_in,

    // ---- Datapath values in ----
    input  wire [31:0]  pc_plus4_in,
    input  wire [31:0]  read_data1_in,
    input  wire [31:0]  read_data2_in,
    input  wire [31:0]  immediate_in,
    input  wire [4:0]   rs1_addr_in,
    input  wire [4:0]   rs2_addr_in,
    input  wire [4:0]   rt_addr_in,
    input  wire [4:0]   rd_addr_in,

    // ---- Control signals out ----
    output reg          reg_write_out,
    output reg          mem_to_reg_out,
    output reg          mem_read_out,
    output reg          mem_write_out,
    output reg          branch_out,
    output reg  [1:0]   alu_op_out,
    output reg          alu_src_out,
    output reg          reg_dst_out,

    // ---- Datapath values out ----
    output reg [31:0]   pc_plus4_out,
    output reg [31:0]   read_data1_out,
    output reg [31:0]   read_data2_out,
    output reg [31:0]   immediate_out,
    output reg [4:0]    rs1_addr_out,
    output reg [4:0]    rs2_addr_out,
    output reg [4:0]    rt_addr_out,
    output reg [4:0]    rd_addr_out
);

    always @(posedge clk) begin
        if (rst || flush) begin
            // rst: normal pipeline clear
            // flush: bubble insertion for load-use stall
            // Control signals zeroed -> instruction becomes
            // a no-op as it flows through EX/MEM/WB.
            reg_write_out   <= 1'b0;
            mem_to_reg_out  <= 1'b0;
            mem_read_out    <= 1'b0;
            mem_write_out   <= 1'b0;
            branch_out      <= 1'b0;
            alu_op_out      <= 2'b00;
            alu_src_out     <= 1'b0;
            reg_dst_out     <= 1'b0;

            pc_plus4_out    <= 32'b0;
            read_data1_out  <= 32'b0;
            read_data2_out  <= 32'b0;
            immediate_out   <= 32'b0;
            rs1_addr_out    <= 5'b0;
            rs2_addr_out    <= 5'b0;
            rt_addr_out     <= 5'b0;
            rd_addr_out     <= 5'b0;
        end
        else begin
            reg_write_out   <= reg_write_in;
            mem_to_reg_out  <= mem_to_reg_in;
            mem_read_out    <= mem_read_in;
            mem_write_out   <= mem_write_in;
            branch_out      <= branch_in;
            alu_op_out      <= alu_op_in;
            alu_src_out     <= alu_src_in;
            reg_dst_out     <= reg_dst_in;

            pc_plus4_out    <= pc_plus4_in;
            read_data1_out  <= read_data1_in;
            read_data2_out  <= read_data2_in;
            immediate_out   <= immediate_in;
            rs1_addr_out    <= rs1_addr_in;
            rs2_addr_out    <= rs2_addr_in;
            rt_addr_out     <= rt_addr_in;
            rd_addr_out     <= rd_addr_in;
        end
    end

endmodule