// =====================================================
// Module      : hazard_detection.v
// Description : Hazard Detection Unit.
//               Detects load-use hazards between the
//               instruction in EX (a load) and the
//               instruction currently in ID.
//               Generates stall/freeze/bubble controls.
//               Purely combinational.
// Author      : Anjali
// =====================================================

module hazard_detection (
    input  wire        id_ex_mem_read,   // load in EX?
    input  wire [4:0]  id_ex_rd,         // destination reg of load in EX
                                          // (already resolved via reg_dst)
    input  wire [4:0]  if_id_rs1,        // rs1 of instruction in ID
    input  wire [4:0]  if_id_rs2,        // rs2 of instruction in ID

    output wire         pc_write,        // 0 = freeze PC
    output wire         if_id_write,     // 0 = freeze IF/ID
    output wire         id_ex_flush      // 1 = insert bubble into ID/EX
);

    // -------------------------------------------------
    // Load-use hazard condition
    // The load's destination register cannot be register
    // 0 for the hazard to be real (x0 writes are discarded).
    // -------------------------------------------------
    wire hazard;

    assign hazard = id_ex_mem_read &&
                     ( (id_ex_rd == if_id_rs1) ||
                       (id_ex_rd == if_id_rs2) ) &&
                     (id_ex_rd != 5'b0);

    // -------------------------------------------------
    // Control outputs
    // hazard = 1  -> freeze PC, freeze IF/ID, bubble ID/EX
    // hazard = 0  -> normal pipeline flow
    // -------------------------------------------------
    assign pc_write    = ~hazard;
    assign if_id_write = ~hazard;
    assign id_ex_flush =  hazard;

endmodule