# Pixel-Art Nostalgia — FPGA VGA Video Generator

An interactive pixel-art display implemented entirely in VHDL on a DE0-CV FPGA development board. The project generates VGA video signals and renders retro-style pixel art directly in digital hardware, allowing users to select between two graphics and change their color palettes using the board's switches.

Developed in July 2023 for PCS3335 — Digital Laboratory A at the Polytechnic School of the University of São Paulo (POLI-USP).

## Features

- VGA video output at 640 × 480 pixels with a 25 MHz pixel clock.
- Horizontal and vertical synchronization (HSYNC and VSYNC).
- 12-bit RGB output (4 bits per color channel).
- Hardware-based pixel rendering using horizontal and vertical coordinates.
- Interactive graphic and color selection through onboard switches.
- Five-state finite-state machine designed for automatic color cycling.

## Implementation

The VHDL design uses a clock divider to derive the pixel clock, horizontal and vertical counters to track the current screen position, and synchronization logic to generate the VGA timing signals.

A rendering process evaluates the pixel coordinates and assigns the corresponding RGB value directly, without storing the image in a framebuffer. A separate finite-state machine selects color states for the automatic color-cycling mode.

### VGA output interface

![FPGA-to-VGA interface](images/scheme.png)

*The FPGA drives four digital bits per color channel through resistor networks to generate analog RGB signals. HSYNC and VSYNC provide the horizontal and vertical synchronization signals.*

### Pixel coordinates and timing

![VGA scan coordinates and timing regions](images/coordinates.png)

*The horizontal and vertical position counters track the scan position across the active image, front and back porches, and synchronization intervals.*


### User controls

| Switch | Function |
| --- | --- |
| SW0 | Selects between the two graphics |
| SW1–SW3 | Selects graphic color variations |
| SW4–SW7 | Selects background colors |
| SW8 | Selects automatic color-cycling mode |

## Results

![FPGA VGA output — first result](images/result-01.jpg)

## Source Code

- [Pixels.vhd](Pixels.vhd) — archived VHDL implementation, including VGA timing, pixel rendering, and color-selection logic.

The original FPGA project and pin-assignment files are not included in this archive. The source is retained for documentation and has not been recompiled or revalidated for this repository.

## Author

- Lucas Soares de Lyra

The retro-game imagery is used as a reference for this academic digital-hardware demonstration. The project is not affiliated with the owners of the referenced characters.
