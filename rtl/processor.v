// =====================================================
// Module      : processor.v
// Description : Top-level 5-stage pipelined RISC processor.
//               Integrates IF, ID, EX, MEM, WB stages with
//               stall-based (no forwarding) hazard handling
//               and early (ID-stage) branch resolution.
// Author      : Anjali
// =====================================================

module processor (
    input wire clk,
    input wire rst
);

    // =====================================================
    // IF STAGE WIRES
    // =====================================================
    wire [31:0] pc_current, pc_next, pc_plus4;
    wire [31:0] if_instruction;
    wire        pc_write;          // from HDU
    wire        branch_taken;      // resolved in ID
    wire [31:0] branch_target;     // computed in ID

    // Next PC: sequential unless a branch resolved in ID says otherwise
    assign pc_next  = branch_taken ? branch_target : pc_plus4;
    assign pc_plus4 = pc_current + 32'd4;

    pc u_pc (
        .clk       (clk),
        .rst       (rst),
        .pc_write  (pc_write),
        .pc_in     (pc_next),
        .pc_out    (pc_current)
    );

    instruction_memory u_imem (
        .address      (pc_current),
        .instruction  (if_instruction)
    );

    // =====================================================
    // IF/ID REGISTER
    // =====================================================
    wire [31:0] ifid_pc_plus4, ifid_instruction;
    wire        if_id_write;    // from HDU
    wire        if_id_flush;    // = branch_taken (from ID)

    assign if_id_flush = branch_taken;

    if_id u_if_id (
        .clk              (clk),
        .rst              (rst),
        .stall            (~if_id_write),   // polarity fix: HDU gives "go", if_id wants "freeze"
        .flush            (if_id_flush),
        .pc_plus4_in      (pc_plus4),
        .instruction_in   (if_instruction),
        .pc_plus4_out     (ifid_pc_plus4),
        .instruction_out  (ifid_instruction)
    );

    // =====================================================
    // ID STAGE
    // =====================================================
    wire [4:0]  id_rs1_addr = ifid_instruction[19:15];
    wire [4:0]  id_rs2_addr = ifid_instruction[24:20];
    wire [4:0]  id_rt_addr  = ifid_instruction[24:20]; // I-type dest (ISA-dependent slice)
    wire [4:0]  id_rd_addr  = ifid_instruction[11:7];
    wire [6:0]  id_opcode   = ifid_instruction[6:0];
    wire [2:0]  id_funct3   = ifid_instruction[14:12];

    wire [31:0] id_read_data1, id_read_data2;
    wire [31:0] id_immediate;

    // Control signals from Control Unit
    wire        c_reg_write, c_mem_to_reg, c_mem_read, c_mem_write;
    wire        c_branch, c_alu_src, c_reg_dst;
    wire [1:0]  c_alu_op;

    // Write-back port wires (driven from WB stage, closes the loop)
    wire [31:0] wb_write_back_data;
    wire [4:0]  wb_write_reg_addr;
    wire        wb_reg_write;

    register_file u_regfile (
        .clk         (clk),
        .rst         (rst),
        .rs1_addr    (id_rs1_addr),
        .rs2_addr    (id_rs2_addr),
        .write_addr  (wb_write_reg_addr),
        .write_data  (wb_write_back_data),
        .reg_write   (wb_reg_write),
        .read_data1  (id_read_data1),
        .read_data2  (id_read_data2)
    );

    control_unit u_control (
        .opcode       (id_opcode),
        .reg_write    (c_reg_write),
        .mem_to_reg   (c_mem_to_reg),
        .mem_read     (c_mem_read),
        .mem_write    (c_mem_write),
        .branch       (c_branch),
        .alu_op       (c_alu_op),
        .alu_src      (c_alu_src),
        .reg_dst      (c_reg_dst)
    );

    immediate_generator u_immgen (
        .instruction  (ifid_instruction),
        .immediate    (id_immediate)
    );

    // Early branch resolution (in ID)
    // BEQ -> funct3 == 3'b000 , BNE -> funct3 == 3'b001 (documented convention)
    wire branch_equal = (id_read_data1 == id_read_data2);
    assign branch_taken = c_branch &&
                            ( (id_funct3 == 3'b000) ?  branch_equal :
                              (id_funct3 == 3'b001) ? ~branch_equal :
                                                        1'b0 );

    assign branch_target = ifid_pc_plus4 + (id_immediate <<< 1);

    // =====================================================
    // HAZARD DETECTION UNIT
    // =====================================================
    wire hdu_id_ex_mem_read;
    wire [4:0] hdu_id_ex_rd;
    wire       id_ex_flush;   // load-use bubble, into ID/EX

    hazard_detection u_hazard (
        .id_ex_mem_read  (hdu_id_ex_mem_read),
        .id_ex_rd        (hdu_id_ex_rd),
        .if_id_rs1       (id_rs1_addr),
        .if_id_rs2       (id_rs2_addr),
        .pc_write        (pc_write),
        .if_id_write     (if_id_write),
        .id_ex_flush     (id_ex_flush)
    );

    // =====================================================
    // ID/EX REGISTER
    // =====================================================
    wire c2_reg_write, c2_mem_to_reg, c2_mem_read, c2_mem_write, c2_branch;
    wire [1:0] c2_alu_op;
    wire c2_alu_src, c2_reg_dst;
    wire [31:0] idex_pc_plus4, idex_read_data1, idex_read_data2, idex_immediate;
    wire [4:0]  idex_rs1_addr, idex_rs2_addr, idex_rt_addr, idex_rd_addr;

    id_ex u_id_ex (
        .clk              (clk),
        .rst              (rst),
        .flush            (id_ex_flush),   // bubble on load-use hazard
        .reg_write_in     (c_reg_write),
        .mem_to_reg_in    (c_mem_to_reg),
        .mem_read_in      (c_mem_read),
        .mem_write_in     (c_mem_write),
        .branch_in        (c_branch),
        .alu_op_in        (c_alu_op),
        .alu_src_in       (c_alu_src),
        .reg_dst_in       (c_reg_dst),
        .pc_plus4_in      (ifid_pc_plus4),
        .read_data1_in    (id_read_data1),
        .read_data2_in    (id_read_data2),
        .immediate_in     (id_immediate),
        .rs1_addr_in      (id_rs1_addr),
        .rs2_addr_in      (id_rs2_addr),
        .rt_addr_in       (id_rt_addr),
        .rd_addr_in       (id_rd_addr),

        .reg_write_out    (c2_reg_write),
        .mem_to_reg_out   (c2_mem_to_reg),
        .mem_read_out     (c2_mem_read),
        .mem_write_out    (c2_mem_write),
        .branch_out       (c2_branch),
        .alu_op_out       (c2_alu_op),
        .alu_src_out      (c2_alu_src),
        .reg_dst_out      (c2_reg_dst),
        .pc_plus4_out     (idex_pc_plus4),
        .read_data1_out   (idex_read_data1),
        .read_data2_out   (idex_read_data2),
        .immediate_out    (idex_immediate),
        .rs1_addr_out     (idex_rs1_addr),
        .rs2_addr_out     (idex_rs2_addr),
        .rt_addr_out      (idex_rt_addr),
        .rd_addr_out      (idex_rd_addr)
    );

    // Feed HDU with EX-stage info (destination resolved same way EX will resolve it)
    assign hdu_id_ex_mem_read = c2_mem_read;
    assign hdu_id_ex_rd       = c2_reg_dst ? idex_rd_addr : idex_rt_addr;

    // =====================================================
    // EX STAGE
    // =====================================================
    wire [3:0]  ex_alu_ctrl;
    wire [31:0] ex_alu_operand_b, ex_alu_result;
    wire        ex_alu_zero;
    wire [4:0]  ex_write_reg_addr;

    assign ex_alu_operand_b = c2_alu_src ? idex_immediate : idex_read_data2;
    assign ex_write_reg_addr = c2_reg_dst ? idex_rd_addr : idex_rt_addr;

    alu_control u_alu_control (
        .alu_op      (c2_alu_op),
        .funct       (idex_immediate[5:0]), // funct bits location is ISA-dependent;
                                             // adjust slice to match your encoding
        .alu_control (ex_alu_ctrl)
    );

    alu u_alu (
        .alu_control  (ex_alu_ctrl),
        .operand_a    (idex_read_data1),
        .operand_b    (ex_alu_operand_b),
        .result       (ex_alu_result),
        .zero         (ex_alu_zero)
    );

    // =====================================================
    // EX/MEM REGISTER
    // =====================================================
    wire c3_reg_write, c3_mem_to_reg, c3_mem_read, c3_mem_write;
    wire [31:0] exmem_alu_result, exmem_write_data;
    wire [4:0]  exmem_write_reg_addr;

    ex_mem u_ex_mem (
        .clk                 (clk),
        .rst                 (rst),
        .reg_write_in        (c2_reg_write),
        .mem_to_reg_in       (c2_mem_to_reg),
        .mem_read_in         (c2_mem_read),
        .mem_write_in        (c2_mem_write),
        .alu_result_in       (ex_alu_result),
        .write_data_in       (idex_read_data2),
        .write_reg_addr_in   (ex_write_reg_addr),

        .reg_write_out       (c3_reg_write),
        .mem_to_reg_out      (c3_mem_to_reg),
        .mem_read_out        (c3_mem_read),
        .mem_write_out       (c3_mem_write),
        .alu_result_out      (exmem_alu_result),
        .write_data_out      (exmem_write_data),
        .write_reg_addr_out  (exmem_write_reg_addr)
    );

    // =====================================================
    // MEM STAGE
    // =====================================================
    wire [31:0] mem_read_data;

    data_memory u_dmem (
        .clk          (clk),
        .mem_read     (c3_mem_read),
        .mem_write    (c3_mem_write),
        .address      (exmem_alu_result),
        .write_data   (exmem_write_data),
        .read_data    (mem_read_data)
    );

    // =====================================================
    // MEM/WB REGISTER
    // =====================================================
    wire [31:0] memwb_mem_read_data, memwb_alu_result;
    wire [4:0]  memwb_write_reg_addr;

    mem_wb u_mem_wb (
        .clk                 (clk),
        .rst                 (rst),
        .reg_write_in        (c3_reg_write),
        .mem_to_reg_in       (c3_mem_to_reg),
        .mem_read_data_in    (mem_read_data),
        .alu_result_in       (exmem_alu_result),
        .write_reg_addr_in   (exmem_write_reg_addr),

        .reg_write_out       (wb_reg_write),
        .mem_to_reg_out      (memwb_mem_to_reg_out_wire),
        .mem_read_data_out   (memwb_mem_read_data),
        .alu_result_out      (memwb_alu_result),
        .write_reg_addr_out  (wb_write_reg_addr)
    );

    wire memwb_mem_to_reg_out_wire;

    // =====================================================
    // WB STAGE
    // =====================================================
    assign wb_write_back_data = memwb_mem_to_reg_out_wire ? memwb_mem_read_data : memwb_alu_result;

endmodule