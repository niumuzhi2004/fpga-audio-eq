# FPGA Audio Equalizer

A two-channel, 13-band audio equalizer implemented in SystemVerilog on the Nexys A7-100T FPGA board, with real-time attenuation control via a LabVIEW graphical interface. 

## Overview

This project implements a 13-band audio equalizer that processes stereo audio at 50K samples per second per channel. The equalizer receives audio through an ADC, filters it across 13 frequency bands using FIR filters, applies independently controllable attenuation coefficients to each band, and outputs the processed audio through a DAC. The attenuation coefficients can be adjusted in real time using a LabVIEW GUI communicating over UART.

## Hardware Architecture

The hardware design consists of:
 - A 13-band FIR filter module supporting two stereo channels
 - An AXI4-Lite FIR peripheral for filter coefficient and attenuation control
 - An AXI4-Lite SPI peripheral for ADC communication
 - An AXI4-Lite SPI peripheral for DAC communication

A testbench program instantiates an AXI4-Lite manager and uses programs to simulate the ADC and the DAC. 

![Testbench Architecture](./.github/assets/architecture.jpg)

In the block-level design, a MicroBlaze soft processor manages UART communication and coefficient updates.

![Block Design](./.github/assets/block-design.png)

## Signal Flow

### Data Flow
```
Audio In → ADC → Unsigned-to-Signed → FIR → Signed-to-Unsigned → DAC → Audio Out
```

### Control Flow
```
LabVIEW GUI → UART → MicroBlaze (Vitis C code) → AXI4-Lite → EqWrapper (SystemVerilog)
```

## Hardware Requirements
 - **FPGA Board**: Digilent Nexys A7-100T (Artix-7)
 - **ADC**: LTC1865L (connected to JA Pmod pins)
 - **DAC**: LTC1654 (connected to JB Pmod pins)
 - Audio input source (PC, smartphone, or function generator)
 - Audio output (speaker or oscilloscope)

## Software Requirements
| Tool | Version |
|---|---|
| Vivado | 2024.2 |
| Vitis Classic | 2024.2 |
| LabVIEW | 2019 SP1 (19.1) |
| LabVIEW VISA | Required for serial communication |

## Setup Instructions

### 1. Recreating the Vivado Project
If the `.xpr` file doesn't open correctly (e.g. due to version mismatch), recreate the project from the TCL script:
 
```tcl
vivado -mode batch -source Vivado/EQ.tcl
```
 
Or from the Vivado GUI: **Tools → Run Tcl Script...**
Then generate the bitstream: **Flow → Generate Bitstream**

### 2. Setting Up Vitis
 
1. Open Vitis Classic and select the `Vitis/` folder as your workspace
2. If the platform is missing, import it: **File → Import → Vitis project exported zip file** or point to `MicroBlaze_wrapper_1/`
3. Build the `Equalizer_system` project
4. Program the FPGA if needed and run the application

### 3. Running the LabVIEW GUI
1. Connect the Nexys A7-100T board via USB
2. Open `LabVIEW/EQ.vi` in LabVIEW 2019 SP1
3. Configure the serial settings:

| Setting | Value |
|---|---|
| VISA Resource Name | Your COM port (e.g. COM7) |
| Baud Rate | 9600 |
| Data Bits | 8 |
| Parity | None |
| Stop Bits | 1.0 |
| Flow Control | None |
 
4. Run the VI
5. Adjust the 13 band sliders (range 0.0 – 1.0) to set attenuation coefficients
6. Press the **Write** button to send the coefficients to the board

![LabVIEW GUI](./.github/assets/equalizer-gui.png)

> The GUI sends coefficients as hexadecimal values over UART, where `0x0000` = 0 and `0x4000` = 1.

## Frequency Band Specifications

| Band # | Filter Type | HPF Corner (Hz) | LPF Corner (Hz) | Transition Bandwidth (Hz) |
| :---: | :--- | :--- | :--- | :---: |
| **1** | Lowpass | 0 | 50 | 350 |
| **2** | Bandpass | 400 | 550 | 350 |
| **3** | Bandpass | 900 | 1.175k | 350 |
| **4** | Bandpass | 1.525k | 1.956k | 350 |
| **5** | Bandpass | 2.306k | 2.933k | 350 |
| **6** | Bandpass | 3.283k | 4.154k | 350 |
| **7** | Bandpass | 4.504k | 5.679k | 350 |
| **8** | Bandpass | 6.029k | 7.587k | 350 |
| **9** | Bandpass | 7.937k | 9.971k | 350 |
| **10** | Bandpass | 10.321k | 12.951k | 350 |
| **11** | Bandpass | 13.301k | 16.676k | 350 |
| **12** | Bandpass | 17.026k | 21.333k | 350 |
| **13** | Highpass | 21.683k | 0 | 350 |
---

* **Sampling Frequency ($f_s$):** 50 kHz
* **Delta2 / Stopband Attenuation:** 40.000 dB
* **Delta1 / Passband Ripple:** 86.810 m (milli-dB)