# Resolved BOM & Hardware Architecture — `lidar_dev` (Rev 1.2)

## 1. Power Budget & Noise Isolation Summary
- **HUB75 RGB Matrix Panel Interface (external via J5 + J4/J7 switched 5 V output):**
  - Supports both **standard 5-wire binary `ABCDE` panels** AND **`7262` (`DP7262`/`FM7262`) serial-row `P3` `64×64` (`1/32` scan) / `1/16`-scan panels** that tie `HUB75` Pin 12 (`ADDR_D`) or Pin 8 (`ADDR_E`) directly to `GND`:
    - `J5` uses a standard IEC 60603-13 keyed shrouded `2×8` box header (`DC3-16P`) for 1:1 IDC-16 ribbon cables.
    - `R53` & `R54` (`10 kΩ` pull-downs on `HUB_D_3V3` and `HUB_E_3V3`) hold `ADDR_D` and `ADDR_E` at `0 V` during MCU reset/boot; `R55` & `R56` (`220 Ω` `0603` series current-limiting resistors) + `JP1` & `JP2` (`D_SEL` / `E_SEL` 3-way factory-bridged solder jumpers) protect `U18`/`U17` (`< 20 mA`) out of the box with no jumper modification required, while allowing optional cut/grounding per panel type.
  - Unconstrained RGB pixels can exceed 30–60 A @ 5 V; onboard `SY8368AQQC` 28 V → 5.0 V synchronous buck supplies up to **8 A continuous (40 W)** from `20 V` USB-PD (`HUSB238_002DD`, I²C `0x08`), OR up to **12 A** via the auxiliary `5 V` `XT30PW-M` input (`J3`).
  - Switched `+5V_PANEL` output is provided simultaneously on **`J4` (`XT30PW-M`)** and **`J7` (`5.08 mm` 2-pole screw terminal block)** so stock panel `VH-4P`-to-wire/spade power leads connect directly without crimping.
  - High-side `INA226AIDGSR` (I²C `0x40`) with `5 mΩ` 2512 shunt (`R_SHUNT`) measures real-time panel current and bus voltage (`Alert` routed to ESP32-P4) so firmware dynamically caps panel PWM brightness to match the active power source (including standard `5 V / 3 A` USB-C).
  - MCU-controlled P-MOSFET (`AO4407A`) high-side load switch (`PANEL_PWR_EN`) completely disconnects the LED panel in standby/boot until rails stabilize.
- **ESP32-P4X Digital Subsystem (~400–600 mA @ 3.3 V):**
  - `TLV62569DBVR` #1 steps `+5V_SYS` → `+3V3` (2 A synchronous buck).
  - `TLV62569DBVR` #2 steps `+3V3` → `+VDD_HP` (~1.25 V core, dynamically regulated via `ESP32-P4X` `EN_DCDC` & `FB_DCDC` with mandatory v3.0+ `2× 499 kΩ` + `22 pF` feedforward network).
- **`STEVAL-VL53L9` Evaluation Board Interface (Optical Center Preserved at `(195.50, 168.00)`):**
  - Replaces the bare `VL53L9CX` (`U3`) and now-redundant external `1.8 V`/`1.2 V` LDOs & translators (`U10`–`U16`) with direct electrical + mechanical mounting for STMicroelectronics' **`STEVAL-VL53L9`** evaluation board (`25.5 × 30.0 mm` module bay `[182.75..208.25, 153.00..183.00]`, keeping the exact `(195.50, 168.00)` `54×42` landscape sensor center):
    - **`J8` (`AFC01-S22FCA-00` / `FH12-22S-0.5SH`, 22-pin `0.5 mm` bottom-contact ZIF)** mates 1:1 via the stock 22-pin FFC cable included with `STEVAL-VL53L9`:
      - Supplies clean, ferrite-isolated **`+3V3_LIDAR`** (`FB1` `120 Ω @ 100 MHz` + `U9` `LDK130M33R` ultra-low-noise LDO + `C44` `10 µF` / `C45` `100 nF` at Pin 22) into `STEVAL-VL53L9`'s onboard `LDK130M28R` (`2.8 V`), `LDK130M18R` (`1.8 V`), and `LDK130M12R` (`1.2 V`) LDOs and `PI4ULS3V204ZBEX` level shifters (factory strapped to `3.3 V` Host I/O via `JP3[1-2]`).
      - Routes MIPI CSI-2 1-lane (`D0_P/N` on Pins 3/2, `CLK_P/N` on Pins 9/8 via `R35`–`R38` `0 Ω`), `12.000 MHz` `AP_CLK` (`480 MHz SPLL / 40` from `ESP32-P4` via `R39` `22 Ω` on Pin 18), `XSHUT` (Pin 17), `SYNC_IN` (`R40` `10 kΩ` pull-up to `+3V3_LIDAR` on Pin 11 so `PI4ULS3V204` never chatters), `INTR` (`R41` `10 kΩ` pull-up on Pin 12), and `3.3 V` I²C (`R43`/`R44` `4.7 kΩ` pull-ups on Pins 21/20, addressing both `VL53L9CX` at `0x29` and onboard `M24C64` EEPROM at `0x55`/`0x5D`).
    - **`J9` (`PinSocket 1×08 P2.54mm`)** at `(186.61..204.39, 180.00)` mates mechanically with `STEVAL-VL53L9`'s downward `1×8` male header (`J2`, `Harwin M20-9990845`) with all 8 socket pins isolated (`NC`) to hold the evaluation module parallel above the clear PCB bay with zero signal contention.

## 2. Verified Active & Connector BOM

| Ref | Function | MPN | Manufacturer | Fab Part Code | Type | Package |
|---|---|---|---|---|---|---|
| U1 | Dual-core RISC-V MCU (32MB PSRAM, v3.0+) | `ESP32-P4NRW32X` | Espressif Systems | `C9900284243` | Extended (Consign/Preorder) | QFN-104 (10×10 mm) |
| U2 | 16 MB QSPI NOR Flash | `W25Q128JVSIQ` | Winbond Elec | `C97521` | Basic | SOIC-8-208mil |
| U4 | USB-C PD 3.0 Sink Controller (I²C `0x08`) | `HUSB238_002DD` | Hynetek | `C7471904` | Extended | DFN-10-1EP (3×3 mm) |
| U5 | 28V → 5.0V 8A Synchronous Buck | `SY8368AQQC` | Silergy Corp | `C207642` | Extended | QFN-12 (3×3 mm custom) |
| U6 | +5V → +3.3V 2A Synchronous Buck | `TLV62569DBVR` | Texas Instruments | `C141836` | Extended | SOT-23-5 |
| U7 | +3.3V → +VDD_HP Core Buck (v3.0+ DCDC) | `TLV62569DBVR` | Texas Instruments | `C141836` | Extended | SOT-23-5 |
| U8 | Panel Current/Power Monitor (I²C `0x40`) | `INA226AIDGSR` | Texas Instruments | `C49851` | Extended | VSSOP-10 (MSOP-10) |
| U9 | +3.3V Ultra-Low-Noise LiDAR Feed LDO (`+3V3_LIDAR`) | `LDK130M33R` | STMicroelectronics | `C2969807` | Extended | SOT-23-5 |
| U17, U18 | HUB75 3.3V→5.0V Octal CMOS Buffers (14 ch) | `SN74HCT245PWR` | Texas Instruments | `C6779` | Extended | TSSOP-20 |
| U19, U20 | USB 2.0 ESD Protection | `USBLC6-2SC6` | STMicroelectronics | `C2827654` | Extended | SOT-23-6 |
| Q1, Q2, Q3 | -30V -12A P-MOSFETs (PD Gate, Aux 5V Gate, Panel Switch) | `AO4407A` | Alpha & Omega | `C2841482` | Extended | SOIC-8 |
| Q4, Q5 | 30V N-MOSFET Gate Drivers | `AO3400A` | Alpha & Omega | `C20917` | Basic | SOT-23 |
| Y1 | 40 MHz ±10 ppm MCU Main Crystal | `XL2EL89CPI-111YLC-40M` | XYX | `C5444549` | Extended | SMD3225-4P |
| Y2 | 32.768 kHz RTC Crystal | `Q13FC13500004` | Seiko Epson | `C32346` | Basic | SMD3215-2P |
| L1 | 2.2 µH 10A+ Buck Power Inductor (`SY8368A`) | `SRG1040-2R2-M` | — | `C53463002` | Extended | SMD 11.5×10.5 mm |
| L2, L3 | 2.2 µH 3A Shielded Inductors (`+3V3` & `VDD_HP`) | `HTMD-4020-2R2-M` | — | `C54321649` | Extended | SMD 4.0×4.0 mm |
| J1, J2 | USB-C 16P Receptacles (PD+JTAG & HS OTG) | `TYPE-C-31-M-12` | Korean Hroparts | `C165948` | Extended | USB-C SMD 16P |
| J3, J4 | Horizontal XT30 Connectors (Aux 5V In & Panel 5V Out) | `XT30PW-M30.G.Y` | Amass | `C431092` | Extended | XT30PW-M Horizontal |
| J5 | HUB75 16-Pin Keyed Shrouded Box Header (IEC 60603-13) | `DC3-16P` | — | `C9196` | Extended | IDC-Header 2×08 P2.54mm |
| J6 | 20-Pin GPIO/UART/I²C Expansion Header | `LAIL-PZ2.54-10PX2-L` | — | `C54950615` | Extended | PinHeader 2×10 P2.54mm |
| J7 | Panel 5V Switched Screw Terminal Block (Parallel w/ J4) | `WJ500V-5.08-2P` | Kangnex | `C8465` | Extended | TerminalBlock 1×02 P5.08mm |
| J8 | `STEVAL-VL53L9` 22-Pin `0.5 mm` Bottom-Contact CSI-2 ZIF | `AFC01-S22FCA-00` | Jushuo (`FH12-22S-0.5SH` eq.) | `C262668` | Extended | FFC/FPC 1×22 P0.50mm Horiz |
| J9 | `STEVAL-VL53L9` `J2` Mechanical Support Socket (`1×8`, `NC`) | `2.54-1*8P` | — | `C27438` | Extended | PinSocket 1×08 P2.54mm Vert |
| — (Ext.) | External 3D dToF LiDAR Evaluation Module (plugs into `J8`+`J9`) | `STEVAL-VL53L9` | STMicroelectronics | — (User Supplied) | External Module | `25.5 × 30.0 mm` Eval PCB |
| R55, R56 | HUB75 `ADDR_D` / `ADDR_E` Short-Circuit Protection (`220 Ω`) | `0603WAF2200T5E` | UNI-ROYAL | `C22962` | Basic | 0603 (`100 mW`) |
| JP1, JP2 | 3-Way Solder Jumpers (`D_SEL`, `E_SEL`; 1–2 bridged default) | — (PCB Copper) | — | — | PCB Feature | SolderJumper-3 P1.3mm |
| SW1, SW2 | Tactile Switches (`RESET`, `BOOT`) | `TS-1187A-B-A-B` | XKB Connection | `C318884` | Basic | SMD 5.1×5.1 mm |
