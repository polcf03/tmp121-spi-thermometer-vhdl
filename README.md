# TMP121 SPI Digital Thermometer Controller (VHDL — Basys 3)

VHDL implementation of an SPI master controller and 7-segment display driver for reading temperature data from a **Texas Instruments TMP121** digital temperature sensor on a **Digilent Basys 3 (Xilinx Artix-7 FPGA)** development board (100 MHz system clock).

## Features

- **SPI Master Interface:** Generates `SPI_CS` and `SPI_CLK` (10 kHz) to periodically sample 16-bit frames from the TMP121 sensor (`SPI_MISO`) via Pmod header.
- **Synchronous RTL Architecture:** Designed strictly using single-edge synchronous `process(CLK)` blocks and concurrent combinational assignments (no combinational processes, latches, multipliers, dividers, or `mod` operators).
- **Hardware-Efficient Decimal Conversion:** Converts the 6-bit integer temperature (`0–63 °C`) into tens and units via concurrent comparators and subtractors, and maps the 4-bit fractional part (`0.0625 °C` resolution) using a ROM lookup table.
- **Dual Display Modes (`MODE`):**
  - **Hexadecimal (`0`):** Displays the masked 16-bit raw temperature frame (`0x1550`, `0x0AA8`, etc.).
  - **Decimal (`1`):** Displays formatted temperature (`DD.dd °C`) with dynamic decimal point activation on the units digit.
- **Basys 3 Peripherals (`XIF`, `SSEG`, `LED`):** Time-multiplexes the onboard 4-digit active-low 7-segment display (`AN0–AN3`, `CA–DP`) and outputs the valid 10-bit temperature payload onto `LED(12 downto 3)`.

## Hardware Demonstration (Basys 3)

| Decimal Mode (`24.81 °C`) | Hexadecimal Mode (`0x0C50`) |
| :---: | :---: |
| ![Basys 3 Decimal Mode](docs/Decimal.jpg) | ![Basys 3 Hexadecimal Mode](docs/Hexadecimal.jpg) |
| *Formatted temperature output (`DD.dd °C`) with active decimal point on the units digit.* | *Masked 16-bit raw SPI payload (`0x0C50`) matching the active onboard LEDs.* |

## TMP121 Data Frame Format

The TMP121 transmits a 16-bit word MSB-first. The controller applies the mask `0001_1111_1111_1000` (`0x1FF8`) to extract the positive temperature bits:

| Bits | Field | Description |
| :--- | :--- | :--- |
| `15..13` | Sign / Padding | Ignored (masked to `0`) |
| `12..7` | Integer Part | 6-bit unsigned integer (`0` to `63 °C`) |
| `6..3` | Fractional Part | 4-bit fraction (`0.0625 °C` per LSB, mapped to `.00`–`.94`) |
| `2..0` | Status / Flags | Ignored (masked to `0`) |

## Port Interface & Basys 3 Mapping (`TOP.vhd`)

| Port | Direction | Width | Basys 3 Peripheral | Description |
| :--- | :---: | :---: | :--- | :--- |
| `CLK` | `in` | 1 | Onboard 100 MHz Oscillator (`W5`) | 100 MHz system clock |
| `RST` | `in` | 1 | Pushbutton (`BTNC` / `U18`) | Synchronous active-high reset |
| `SPI_MISO` | `in` | 1 | Pmod Header (`JA` / `JB`) | Serial data input from TMP121 |
| `MODE` | `in` | 1 | Slide Switch (`SW0` / `V17`) | Display mode selector (`0`: Hexadecimal, `1`: Decimal) |
| `SPI_CLK` | `out` | 1 | Pmod Header (`JA` / `JB`) | SPI serial clock (10 kHz during read state) |
| `SPI_CS` | `out` | 1 | Pmod Header (`JA` / `JB`) | Active-low SPI chip select |
| `SPI_MISO_TEST` | `out` | 1 | Pmod / Debug Pin | Pass-through debug output of `SPI_MISO` |
| `LED` | `out` | 16 | Onboard LEDs (`LD15..LD0`) | Displays extracted 10-bit temperature data on `LED(12 downto 3)` |
| `XIF` | `out` | 4 | 7-Segment Anodes (`AN3..AN0`) | Active-low digit enable signals for the 4-digit display |
| `SSEG` | `out` | 8 | 7-Segment Cathodes (`CA..CG, DP`) | Active-low segment cathodes (`a b c d e f g dp`) |

## Project Structure

```text
├── docs/
│   ├── Decimal.jpg        # Basys 3 hardware test showing temperature in decimal mode (24.81 °C)
│   └── Hexadecimal.jpg    # Basys 3 hardware test showing raw frame in hexadecimal mode (0x0C50)
├── src/
│   └── TOP.vhd            # Main synthesizable RTL design (FSM, SPI master, BCD/ROM converter, display mux)
├── sim/
│   └── TB_TOP.vhd         # Self-contained ModelSim testbench with 5 TMP121 test frames
└── README.md              # Project documentation
