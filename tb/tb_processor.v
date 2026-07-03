// =====================================================
// Module      : tb_processor.v
// Description : Testbench for the top-level 5-stage
//               pipelined RISC processor (processor.v).
//               Generates clock/reset, runs the DUT for
//               a fixed number of cycles, dumps a VCD
//               waveform, and prints per-cycle pipeline
//               activity (PC, fetched instruction, and
//               write-back activity) using hierarchical
//               references into the DUT.
// =====================================================

`timescale 1ns / 1ps

module tb_processor;

    // -----------------------------------------------
    // DUT interface signals
    // -----------------------------------------------
    reg  clk;
    reg  rst;

    // -----------------------------------------------
    // Instantiate the DUT
    // -----------------------------------------------
    processor uut (
        .clk (clk),
        .rst (rst)
    );

    // -----------------------------------------------
    // Clock generation: 10ns period (100MHz)
    // -----------------------------------------------
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // -----------------------------------------------
    // Reset sequence
    // -----------------------------------------------
    initial begin
        rst = 1'b1;
        repeat (3) @(posedge clk);
        rst = 1'b0;
    end

    // -----------------------------------------------
    // Optional instruction memory preload.
    //
    // instruction_memory.v is not included in this
    // testbench, so its internal storage array name is
    // unknown here. If your instruction_memory module
    // stores instructions in an array (e.g. "mem"), you
    // can preload it with a hex/bin program image by
    // uncommenting and adjusting the line below to match
    // your signal name:
    //
    //   initial $readmemh("program.hex", uut.u_imem.mem);
    //
    // Alternatively, have instruction_memory.v itself
    // perform the $readmemh in its own initial block.
    // -----------------------------------------------

    // -----------------------------------------------
    // Waveform dump
    // -----------------------------------------------
    initial begin
        $dumpfile("processor_tb.vcd");
        $dumpvars(0, tb_processor);
    end

    // -----------------------------------------------
    // Cycle-by-cycle monitor
    //
    // Uses hierarchical references into internal DUT
    // wires (legal for simulation, not for synthesis)
    // to report fetch and write-back activity every
    // clock edge after reset is released.
    // -----------------------------------------------
    integer cycle_count;

    initial cycle_count = 0;

    always @(posedge clk) begin
        if (!rst) begin
            cycle_count = cycle_count + 1;
            $display("---------------------------------------------------------");
            $display("Cycle %0d @ time %0t", cycle_count, $time);
            $display("  IF : PC=0x%08h  Instruction=0x%08h",
                       uut.pc_current, uut.if_instruction);
            $display("  ID : branch_taken=%b  branch_target=0x%08h",
                       uut.branch_taken, uut.branch_target);
            if (uut.wb_reg_write) begin
                $display("  WB : reg_write=1  dest=x%0d  data=0x%08h",
                           uut.wb_write_reg_addr, uut.wb_write_back_data);
            end
        end
    end

    // -----------------------------------------------
    // Simulation length control
    //
    // Adjust CYCLES_TO_RUN based on the size of your
    // test program. Simulation ends automatically after
    // this many clock cycles post-reset.
    // -----------------------------------------------
    localparam integer CYCLES_TO_RUN = 200;

    initial begin
        @(negedge rst);                     // wait for reset to deassert
        repeat (CYCLES_TO_RUN) @(posedge clk);
        $display("===========================================================");
        $display("Simulation finished after %0d cycles.", CYCLES_TO_RUN);
        $finish;
    end

    // -----------------------------------------------
    // Safety timeout in case the design hangs
    // -----------------------------------------------
    initial begin
        #100000;
        $display("ERROR: Simulation timeout reached without finishing.");
        $finish;
    end

endmodule