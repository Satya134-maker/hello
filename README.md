# Digital Home Security System

A small FPGA-based home-security **alarm demonstrator** written in Verilog. Two active-low switch inputs represent two security zones. Each zone independently controls an indicator LED, while either triggered zone activates a shared buzzer output.

> **Scope:** The current hardware design is a simple combinational demonstration. It does not include dedicated door/motion sensors, alarm arming, a latched alarm, communications, or fail-safe behavior. Do not rely on it as a complete or certified home-security system.

## Table of contents

- [Project overview](#project-overview)
- [Features](#features)
- [How it works](#how-it-works)
- [Hardware interface](#hardware-interface)
- [Repository layout](#repository-layout)
- [Requirements](#requirements)
- [Build and program](#build-and-program)
- [Verification checklist](#verification-checklist)
- [Limitations and future improvements](#limitations-and-future-improvements)

## Project overview

The design targets an FPGA-based device project created with Renesas Go Configure Software Hub. Its top-level Verilog module is `Verilog_switch_LED2`, located at `Verilog_switch_LED2/ffpga/src/main.v`. The two switch inputs are treated as security-zone triggers:

1. Triggering zone 1 turns on LED 1.
2. Triggering zone 2 turns on LED 2.
3. Triggering either zone, or both, turns on the buzzer output.

The logic is intentionally small and suitable as a starting point for learning basic RTL, FPGA I/O, and alarm-indicator logic.

## Features

- Two independent switch/zone inputs.
- One dedicated LED indicator for each input.
- One shared alarm/buzzer output activated by either input.
- Explicit output-enable signals for the LEDs and buzzer.
- Pure combinational logic; no clock is required by the current RTL.

## How it works

The inputs are **active-low**: a logic `0` means the corresponding switch/zone is triggered, and a logic `1` means it is inactive. The RTL inverts each input for its LED and ORs the two active-high trigger signals for the buzzer:

$$
\begin{aligned}
\text{LED1} &= \neg\text{sw\_in} \\
\text{LED2} &= \neg\text{sw\_in\_1} \\
\text{BUZZER} &= (\neg\text{sw\_in}) \lor (\neg\text{sw\_in\_1})
\end{aligned}
$$

Both LED output-enable signals and the buzzer output-enable signal are tied high (`1`), enabling their output drivers.

| `sw_in` | `sw_in_1` | LED 1 | LED 2 | Buzzer | Interpretation |
|:---:|:---:|:---:|:---:|:---:|---|
| 1 | 1 | 0 | 0 | 0 | Both zones inactive |
| 0 | 1 | 1 | 0 | 1 | Zone 1 triggered |
| 1 | 0 | 0 | 1 | 1 | Zone 2 triggered |
| 0 | 0 | 1 | 1 | 1 | Both zones triggered |

The buzzer is **not latched**: it turns off as soon as both inputs return to `1`.

## Hardware interface

| Verilog port | Direction | Meaning | Active behavior |
|---|---|---|---|
| `sw_in` | Input | Zone/switch 1 | `0` = triggered |
| `sw_in_1` | Input | Zone/switch 2 | `0` = triggered |
| `ext_led` | Output | Zone 1 indicator | High when `sw_in` is low |
| `ext_led_en` | Output | LED 1 output enable | Always high |
| `ext_led_1` | Output | Zone 2 indicator | High when `sw_in_1` is low |
| `ext_led_en_1` | Output | LED 2 output enable | Always high |
| `ext_buzzer` | Output | Shared audible alarm signal | High when either input is low |
| `ext_buzzer_en` | Output | Buzzer output enable | Always high |

The `.ffpga` project contains the device configuration and I/O design. Confirm the physical pin assignments and electrical characteristics in the target project and device documentation before connecting hardware. Use suitable current-limiting or driver circuitry for LEDs and buzzers; do not connect loads directly if their voltage or current requirements exceed the FPGA I/O ratings. Ensure input levels and any required pull-ups match the selected hardware.

## Repository layout

```text
.
├── README.md
└── Verilog_switch_LED2/
    ├── Verilog_switch_LED2.ffpga   # Go Configure project and device design
    └── ffpga/
        ├── src/
        │   └── main.v              # Top-level Verilog RTL
        └── build/                  # Generated synthesis, reports, and bitstream data
```

The `build` directory contains generated implementation artifacts. The Verilog source is the primary editable logic; regenerate implementation outputs with the project tool after changing the RTL.

## Requirements

- Renesas Go Configure Software Hub compatible with the supplied `.ffpga` project.
- The target FPGA/device and a supported programming/debug setup for hardware testing.
- Basic Verilog HDL familiarity to modify the logic.

Tool versions and exact programming steps depend on the target device and installed Go Configure Software Hub release. Consult the device/project documentation for the correct build, pin, voltage, and programming settings.

## Build and program

1. Clone or download this repository.
2. Open `Verilog_switch_LED2/Verilog_switch_LED2.ffpga` in Renesas Go Configure Software Hub.
3. Review the project target, I/O assignments, and electrical settings for your hardware.
4. Open `Verilog_switch_LED2/ffpga/src/main.v` to inspect or edit the RTL.
5. Run the project’s supported synthesis/build flow in Go Configure Software Hub. Review the generated reports for errors before programming.
6. Program the configured device using the supported hardware interface and verify the I/O behavior with current-limited, compatible components.

Do not assume the generated files in `ffpga/build` are current after editing `main.v`; rebuild the project before programming.

## Verification checklist

For a basic bench or board check, verify the following cases:

- Both inputs high: both LEDs and the buzzer are low.
- Only `sw_in` low: LED 1 and the buzzer are high; LED 2 is low.
- Only `sw_in_1` low: LED 2 and the buzzer are high; LED 1 is low.
- Both inputs low: both LEDs and the buzzer are high.
- All three output-enable signals remain high in every case.

## Limitations and future improvements

The current implementation responds directly to switch levels. It has no clocked sampling, input synchronizers, debounce filtering, alarm latch/reset, arm/disarm control, entry/exit delay, tamper detection, sensor fault handling, backup power, or notification interface. A practical security design would need appropriate sensors and conditioning, a defined arming and reset policy, fault handling, electrical protection, and testing appropriate to its intended use. These are possible future extensions, not features of the current RTL.
