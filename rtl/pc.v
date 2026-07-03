// =============================================================
// Module      : pc.v
// Description : Program Counter register for 5-stage pipeline
// Author      : [Your Name]
// =============================================================
// The PC holds the address of the instruction being fetched.
// It supports:
//   - synchronous reset to 0
//   - freezing (stall) when pc_write = 0
//   - branch redirection when branch_taken = 1
// =============================================================

module pc (
    input  wire        clk,
    input  wire        rst,
    input  wire        pc_write,       // 0 = freeze PC (stall)
    input  wire        branch_taken,   // 1 = load branch_target
    input  wire [31:0] branch_target,
    output reg  [31:0] pc_out
);

    // -----------------------------------------------------------
    // Sequential logic: PC updates on the rising edge of the clock
    // -----------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            pc_out <= 32'h00000000;
        end
        else if (branch_taken) begin
            pc_out <= branch_target;
        end
        else if (pc_write) begin
            pc_out <= pc_out + 32'd4;
        end
        // else: pc_write == 0 and no branch -> PC holds value (stall)
    end

endmodule