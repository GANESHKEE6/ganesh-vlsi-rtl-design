# RV32I Single-Cycle Processor

A custom 32-bit RISC-V processor based on the **RV32I base integer instruction set**, designed and implemented in **Verilog HDL**.

The project brings together the instruction-fetch logic, instruction decoder/control unit, datapath, ALU, register file, and instruction/data memories to execute instructions in a single-cycle datapath architecture.

> **Project status:** The attached RTL source archive contains the processor modules and an integrated top-level module. It does not include a testbench, Vivado project, constraints, or FPGA programming files.

## Features

- 32-bit processor datapath
- 32 general-purpose 32-bit registers
- Register `x0` is protected from writes
- Program-counter update logic for sequential execution, branches, and jumps
- Immediate generation for the supported instruction formats
- Arithmetic, logical, shift, comparison, and address-generation operations
- Byte, half-word, and word load/store datapath support
- Separate instruction and data memories

## Supported instruction groups

The RTL decode and execution logic includes the following instruction groups:

| Instruction format / group | Implemented instructions |
|---|---|
| R-type | `ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND` |
| I-type arithmetic | `ADDI`, `SLTI`, `SLTIU`, `XORI`, `ORI`, `ANDI`, `SLLI`, `SRLI`, `SRAI` |
| Loads | `LB`, `LH`, `LW`, `LBU`, `LHU` |
| Stores | `SB`, `SH`, `SW` |
| Conditional branches | `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU` |
| Upper immediate | `LUI`, `AUIPC` |
| Jumps | `JAL`, `JALR` |

This is a description of the instructions represented in the supplied RTL. It should not be interpreted as a claim that every optional or privileged RISC-V extension is implemented.

## Architecture

The processor is organized around the following modules:

```text
                         +----------------------+
                         |    instruction       |
                         |       memory         |
                         +----------+-----------+
                                    |
                                    v
                         +----------------------+
                         | Instruction Fetch    |
                         | Unit (PC update)     |
                         +----------+-----------+
                                    |
                                    v
                         +----------------------+
                         |     Control Unit     |
                         | Instruction Decode   |
                         +----------+-----------+
                                    |
                                    v
+----------------------+  +----------------------+  +----------------------+
|    Register File     |<->|     Data Path Unit   |<->| Arithmetic Logic     |
| 32 x 32-bit regs     |  | Immediate generation |  | Unit (ALU)           |
+----------------------+  +----------+-----------+  +----------------------+
                                    |
                                    v
                         +----------------------+
                         |    Data Memory       |
                         |    64 x 32-bit       |
                         +----------------------+
```

The diagram is a conceptual view of the RTL module connections; the actual integration is defined by `r_type_top.v`.

## Repository structure

```text
.
├── arithemetic_logic_unit.v   # Arithmetic, logical, compare, and address operations
├── control_unit.v             # Instruction decoding and control-signal generation
├── data_memory_unit.v         # Data-memory read and write operations
├── data_path_unit.v           # ALU, register-file, and memory datapath connections
├── instruction_fetch_unit.v   # Program counter and next-PC selection
├── instruction_memory.v       # Instruction storage and initialization program
├── instruction_top.v          # Earlier/standalone instruction-top module (commented out)
├── register_file.v             # 32 x 32-bit general-purpose register file
└── r_type_top.v                # Integrated processor top-level module
```

## Module overview

| Module | Responsibility |
|---|---|
| `r_type_top` | Connects instruction memory, fetch unit, control unit, and datapath. This is the integrated top-level module. |
| `instruction_fetch_unit` | Maintains the PC and selects the next address for sequential execution, branches, and jumps. |
| `instruction_memory` | Supplies the 32-bit instruction using the current byte address. The supplied RTL initializes a demonstration program when reset is asserted. |
| `control_unit` | Decodes instruction fields and generates register-write, load/store, branch, jump, and ALU control signals. |
| `data_path_unit` | Extracts register indices and immediates, connects the ALU, register file, and data memory, and produces branch/jump results. |
| `arithemetic_logic_unit` | Performs arithmetic, logical, shift, comparison, address-generation, and jump-link calculations. |
| `register_file` | Implements 32 registers of 32 bits each, with two combinational read ports and clocked writes. Writes to `x0` are blocked. |
| `data_memory_unit` | Implements a 64-word, 32-bit data memory with byte, half-word, and word access logic. |

## Memory organization

### Instruction memory

- Declared as a byte array: `mem[0:430]`.
- The instruction output is assembled from four consecutive bytes at the current PC.
- The supplied RTL loads a demonstration instruction sequence when `reset` is asserted.
- Instructions are read using the byte-addressed PC.

### Data memory

- Declared as 64 entries of 32 bits each (256 bytes total).
- Supports byte (`SB`/`LB`/`LBU`), half-word (`SH`/`LH`/`LHU`), and word (`SW`/`LW`) operations in the RTL.
- Store and load behavior is selected using the instruction's `funct3` field.
- The current implementation contains alignment checks for half-word and word accesses.

## Top-level interface

The integrated top-level module is `r_type_top`:

```verilog
module r_type_top(
    input clk,
    input reset
);
```

- `clk`: processor clock.
- `reset`: reset signal used by the integrated modules.

The top-level module has no external data or status outputs in the supplied RTL. Internal signals such as the PC, instruction, and register values can be observed in simulation using the simulator's waveform or hierarchy view.

## Running the RTL

The ZIP contains Verilog source files only. To simulate the design:

1. Create or open a Verilog simulation project in a simulator such as AMD Vivado Simulator.
2. Add all the `.v` files listed in the repository structure.
3. Set `r_type_top` as the design top.
4. Create a testbench that generates `clk` and asserts/deasserts `reset`.
5. Add internal signals such as the PC, decoded instruction, control signals, ALU result, and register-file contents to the waveform.
6. Run the simulation and inspect the execution sequence and final register/memory values.

A testbench is **not included** in this source archive, so simulation requires a separately created testbench. No specific simulation result or FPGA implementation result is claimed by this README.

## Tools and language

- **HDL:** Verilog
- **Target / workflow:** RTL design and simulation; FPGA implementation can be added as a subsequent project step.
- **Suggested simulator:** AMD Vivado Simulator (XSim)

The supplied archive does not identify a verified tool version or include a board-specific constraints file.

## Current scope and possible future work

Possible next steps for extending the project include:

- Develop a self-checking testbench for the supported instruction set.
- Add directed tests for branches, jumps, load/store sizes, and signed/unsigned comparisons.
- Verify reset behavior and instruction sequencing.
- Review synthesis results and timing.
- Add FPGA constraints and a board-level wrapper for hardware demonstration.
- Extend the design with additional RISC-V system instructions or other architectural features.

## Contributing

Suggestions, bug reports, and improvements are welcome. When reporting an issue, include the instruction being tested, expected behavior, observed behavior, and (if possible) a simulation waveform.

## License

No license file was included in the supplied RTL archive. Add a `LICENSE` file before making the repository open source, and choose a license that matches how you want others to use the project.
