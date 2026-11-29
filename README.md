![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/fpga/badge.svg)

# 8-bit Custom CPU (`tt_um_theovoltsis_cpu`)

An 8-bit Von Neumann CPU implemented in SystemVerilog for **Tiny Tapeout (SKY130A, 1×1 tile)**, featuring a signed ALU, 16-byte RAM, Live and Program execution modes, an integrated TinyVGA controller, and a custom GDSII macro (`thv_art`).

- **Read the full project documentation:** [docs/info.md](docs/info.md)
- **Technical Report (PDF):** Available in the `docs/` directory.

---

## Architecture & Key Specifications

- **Architecture:** 8-bit Von Neumann CPU with a 2-state FSM (`FETCH` / `EXECUTE`)
- **ALU:** 8-bit signed arithmetic & logic unit with Overflow flag (`uio_out[7]`)
- **Memory:** 16-byte on-chip RAM
- **Operating Modes:**
  - **Live Mode (`uio_in[0] = 1`):** Direct execution using input switches (`ui_in`) and opcode (`uio_in[6:3]`)
  - **Program Mode (`uio_in[0] = 0`):** Sequential instruction execution from internal 16-byte RAM
- **Video Output (`uio_in[1] = 1`):** Integrated TinyVGA controller (640×480 @ 60 Hz) multiplexed on `uo_out[7:0]`
- **Technology & Area:** SKY130A PDK, `1×1` tile (including custom `thv_art` macro)
- **Target Clock Frequency:** 25.175 MHz (VGA standard; STA verified at 40 ns clock period)

---

## Pinout Summary

| Pin | Direction | Function |
| :--- | :---: | :--- |
| `ui[3:0]` | Input | `sw_data[3:0]` / `sw_addr[3:0]` |
| `ui[7:4]` | Input | `sw_data[7:4]` |
| `uo[7:0]` | Output | `Accumulator[7:0]` (`uio[1]=0`) / TinyVGA `R1, G1, B1, VSync, R0, G0, B0, HSync` (`uio[1]=1`) |
| `uio[0]` | Input | Live Mode (`1` = Live, `0` = RAM Program) |
| `uio[1]` | Input | VGA Mode (`1` = TinyVGA, `0` = Accumulator) |
| `uio[2]` | Unused | — |
| `uio[6:3]` | Input | `Opcode[3:0]` |
| `uio[7]` | Output | Signed Overflow Flag |

---

## Repository Structure

```text
.
├── src/
│   ├── tt_um_theovoltsis_cpu.sv   # Top-level Tiny Tapeout module
│   ├── controler.sv               # 2-state FSM (FETCH/EXECUTE) & control unit
│   ├── alu.sv                     # 8-bit signed ALU with overflow detection
│   ├── ram.sv                     # 16-byte internal RAM
│   ├── vga_out.sv                 # TinyVGA 640×480 @ 60 Hz controller
│   └── config.json                # LibreLane / OpenLane SKY130A configuration
├── macros/
│   ├── thv_art.gds                # Custom GDSII artwork macro
│   └── thv_art.lef                # Custom LEF abstract
├── test/
│   ├── tb.v                       # Verilog testbench wrapper
│   └── test.py                    # cocotb functional verification (RTL & Gate-Level)
├── docs/
│   └── info.md                    # Detailed datasheet & hardware testing guide
├── .github/workflows/             # Automated Tiny Tapeout CI (gds, test, docs, precheck)
├── info.yaml                      # Tiny Tapeout project metadata & pinout
└── LICENSE                        # Apache License 2.0
