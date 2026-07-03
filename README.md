# 5-Stage Pipelined RISC Processor

A Verilog implementation of a classic 5-stage pipelined RISC processor
(IF → ID → EX → MEM → WB), using stall-based hazard handling
(no forwarding) and early branch resolution in the ID stage.

## Author
Anjali

## Pipeline Overview

| Stage | Description |
|-------|-------------|
| **IF**  | Fetches the instruction at `pc_current` from instruction memory. Computes `pc_plus4`. |
| **ID**  | Decodes the instruction, reads the register file, generates the immediate, generates control signals, and **resolves branches early** (BEQ/BNE) using the just-read register values. |
| **EX**  | Performs the ALU operation using `alu_control` to derive the operation from `alu_op`/`funct`. |
| **MEM** | Accesses data memory for loads/stores. |
| **WB**  | Writes the result (ALU result or memory read data) back to the register file. |

Branches are resolved in ID rather than EX/MEM, which means only one
bubble/flush cycle is needed for taken branches (the instruction fetched
in IF the cycle after the branch is flushed via `if_id_flush`).

## Hazard Handling

- **Load-use hazard**: Detected by the `hazard_detection` unit by comparing
  the register(s) being read in ID against the destination register of the
  instruction currently in ID/EX when that instruction is a load
  (`id_ex_mem_read`). On a match, the PC and IF/ID register are stalled
  (`pc_write`, `if_id_write`) and a bubble is inserted into ID/EX
  (`id_ex_flush`).
- **Control hazard**: Since branches resolve in ID, the instruction fetched
  immediately after a branch is speculatively fetched and then flushed
  from IF/ID (`if_id_flush = branch_taken`) if the branch is taken.
- **No data forwarding**: This design relies entirely on stalling; there is
  no EX/MEM or MEM/WB forwarding path. RAW hazards other than load-use are
  expected to be handled by inserting NOPs in the assembled program, or by
  extending the design with a forwarding unit.

## Module List

The top-level `processor.v` instantiates the following submodules
(expected to be provided as separate files in the same project, not
included here):

- `pc` — program counter register
- `instruction_memory` — IF-stage instruction ROM/RAM
- `if_id` — IF/ID pipeline register
- `register_file` — general-purpose register file
- `control_unit` — main control signal decoder
- `immediate_generator` — sign-extends/builds immediates from the instruction
- `hazard_detection` — load-use hazard detector / stall controller
- `id_ex` — ID/EX pipeline register
- `alu_control` — derives the ALU operation from `alu_op` and `funct`
- `alu` — arithmetic/logic unit
- `ex_mem` — EX/MEM pipeline register
- `data_memory` — MEM-stage data RAM
- `mem_wb` — MEM/WB pipeline register

## Files in This Delivery

- `processor.v` — top-level pipelined processor (provided)
- `tb_processor.v` — testbench (this delivery)
- `README.md` — this file

## Running the Simulation

Using Icarus Verilog:

```bash
iverilog -o processor_sim processor.v tb_processor.v <other_submodule_files>.v
vvp processor_sim
```

This will:
1. Reset the processor for 3 clock cycles.
2. Run the pipeline for `CYCLES_TO_RUN` cycles (200 by default, edit the
   `localparam` in `tb_processor.v` to change this).
3. Print per-cycle fetch (`PC`, instruction) and write-back
   (destination register, data) activity to the console.
4. Dump a `processor_tb.vcd` waveform file you can inspect with GTKWave:

```bash
gtkwave processor_tb.vcd
```

### Loading a Test Program

`instruction_memory.v` is not included in this delivery, so the testbench
cannot preload it directly. If your `instruction_memory` module stores
instructions in an internal array (commonly named `mem`), you can preload
a program in `tb_processor.v` with:

```verilog
initial $readmemh("program.hex", uut.u_imem.mem);
```

adjusting `u_imem.mem` to match the actual instance/array name used in
your `instruction_memory` implementation. Alternatively, perform the
`$readmemh` call inside `instruction_memory.v` itself.

## Known Design Notes / Things to Double-Check

These are called out in the code comments and are worth verifying against
your specific ISA encoding before relying on results:

- `id_rt_addr` (I-type destination) is taken from `instruction[24:20]`,
  the same field as `rs2` — confirm this matches your ISA's I-type layout.
- `alu_control` derives the operation from `idex_immediate[5:0]`, i.e. the
  low bits of the *immediate*, not a dedicated `funct` field from the
  instruction. Confirm this is intentional for your encoding.
- `branch_target` is computed as `ifid_pc_plus4 + (immediate << 1)`. Adjust
  the shift amount if your ISA uses word-aligned (`<<2`) or byte-aligned
  (`<<0`) branch offsets.
- BEQ/BNE are distinguished purely by `funct3` (`000`/`001`); other
  `funct3` values result in `branch_taken = 0`.
- There is no data forwarding — only stalling for load-use hazards.

## Testbench Design Notes

- The testbench uses **hierarchical signal references** (e.g.
  `uut.pc_current`, `uut.wb_reg_write`) to observe internal pipeline
  activity, since `processor`'s only ports are `clk` and `rst`. This is
  valid for simulation but will not synthesize — it's for verification
  only.
- No self-checking assertions/scoreboard are included, since the
  functional behavior depends on submodules and a test program that
  weren't provided. Extend the `always @(posedge clk)` monitor block with
  expected-value checks once you have a known-good test program.
