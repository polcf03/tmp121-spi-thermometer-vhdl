# TMP121 SPI Digital Thermometer Controller (VHDL)

VHDL implementation of an SPI master controller and 7-segment display driver for reading temperature data from a **Texas Instruments TMP121** digital temperature sensor on an FPGA (100 MHz system clock).

## Features

- **SPI Master Interface:** Generates `SPI_CS` and `SPI_CLK` (10 kHz) to periodically sample 16-bit frames from the TMP121 sensor (`SPI_MISO`).
- **Synchronous RTL Architecture:** Designed strictly using single-edge synchronous `process(CLK)` blocks and concurrent combinational assignments (no combinational processes, latches, multipliers, dividers, or `mod` operators).
- **Hardware-Efficient Decimal Conversion:** Converts the 6-bit integer temperature (`0–63 °C`) into tens and units via concurrent comparators and subtractors, and maps the 4-bit fractional part (`0.0625 °C` resolution) using a ROM lookup table.
- **Dual Display Modes (`MODE`):**
  - **Hexadecimal (`0`):** Displays the masked 16-bit raw temperature frame (`0x1550`, `0x0AA8`, etc.).
  - **Decimal (`1`):** Displays formatted temperature (`DD.dd °C`) with dynamic decimal point activation on the units digit.
- **7-Segment Multiplexing & LED Output:** Time-multiplexes 4 active-low 7-segment displays (`XIF`, `SSEG`) and outputs the valid 10-bit temperature payload onto `LED(12 downto 3)`.

## TMP121 Data Frame Format

The TMP121 transmits a 16-bit word MSB-first. The controller applies the mask `0001_1111_1111_1000` (`0x1FF8`) to extract the positive temperature bits:

| Bits | Field | Description |
| :--- | :--- | :--- |
| `15..13` | Sign / Padding | Ignored (masked to `0`) |
| `12..7` | Integer Part | 6-bit unsigned integer (`0` to `63 °C`) |
| `6..3` | Fractional Part | 4-bit fraction (`0.0625 °C` per LSB, mapped to `.00`–`.94`) |
| `2..0` | Status / Flags | Ignored (masked to `0`) |

## Port Interface (`TOP.vhd`)

| Port | Direction | Width | Description |
| :--- | :---: | :---: | :--- |
| `CLK` | `in` | 1 | 100 MHz system clock |
| `RST` | `in` | 1 | Synchronous active-high reset |
| `SPI_MISO` | `in` | 1 | Serial data input from TMP121 |
| `MODE` | `in` | 1 | Display mode selector (`0`: Hexadecimal, `1`: Decimal) |
| `SPI_CLK` | `out` | 1 | SPI serial clock (10 kHz during read state) |
| `SPI_CS` | `out` | 1 | Active-low SPI chip select |
| `SPI_MISO_TEST` | `out` | 1 | Pass-through debug output of `SPI_MISO` |
| `LED` | `out` | 16 | Displays extracted 10-bit temperature data on `LED(12 downto 3)` |
| `XIF` | `out` | 4 | Active-low digit enable signals for the 4-digit 7-segment display |
| `SSEG` | `out` | 8 | Active-low segment cathodes (`a b c d e f g dp`) |

## Project Structure

```text
├── TOP.vhd        # Main synthesizable RTL design (FSM, SPI master, BCD/ROM converter, display mux)
├── TB_TOP.vhd     # Self-contained ModelSim testbench with 5 TMP121 test frames
└── README.md      # Project documentation

## Hardware Demonstration (Basys 3)

| Decimal Mode (`24.81 °C`) | Hexadecimal Mode (`0x0C50`) |
| :---: | :---: |
| ![Basys 3 Decimal Mode](docs/Decimal.jpg) | ![Basys 3 Hexadecimal Mode](docs/Hexadecimal.jpg) |
| *Formatted temperature output (`DD.dd °C`) with active decimal point on the units digit.* | *Masked 16-bit raw SPI payload (`0x0C50`) matching the active onboard LEDs.* |
