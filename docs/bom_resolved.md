# Resolved BOM & Hardware Architecture — `lidar_dev`

## 1. Power Budget & Noise Isolation Summary
- **HUB75 54×42 RGB Matrix Panel (external via J5 + J4 switched 5 V output):**
  - Unconstrained 2,268 RGB pixels can exceed 30–60 A @ 5 V; onboard `SY8368AQQC` 28 V → 5.0 V synchronous buck supplies up to **8 A continuous (40 W)** from `20 V` USB-PD (`HUSB238_002DD`, I²C `0x08`), OR up to **12 A** via the auxiliary `5 V` `XT30PW-M` input (`J3`).
  - High-side `INA226AIDGSR` (I²C `0x40`) with `5 mΩ` 2512 shunt (`R_SHUNT`) measures real-time panel current and bus voltage (`Alert` routed to ESP32-P4) so firmware dynamically caps panel PWM brightness to match the active power source (including standard `5 V / 3 A` USB-C).
  - MCU-controlled P-MOSFET (`AO4407A`) high-side load switch (`PANEL_PWR_EN`) completely disconnects the LED panel in standby/boot until rails stabilize.
- **ESP32-P4X Digital Subsystem (~400–600 mA @ 3.3 V):**
  - `TLV62569DBVR` #1 steps `+5V_SYS` → `+3V3` (2 A synchronous buck).
  - `TLV62569DBVR` #2 steps `+3V3` → `+VDD_HP` (~1.25 V core, dynamically regulated via `ESP32-P4X` `EN_DCDC` & `FB_DCDC` with mandatory v3.0+ `2× 499 kΩ` + `22 pF` feedforward network).
- **VL53L9CX Isolated Clean Analog/Optical Subsystem (~150 mW typical, pulsed VCSEL):**
  - Isolated from `+5V_SYS` via `120 Ω @ 100 MHz` ferrite bead (`FB1`) + bulk decoupling into three dedicated low-noise LDOs:
    - `+3V3_LIDAR` (`LDK130M33R` ultra-low-noise LDO with `10 nF` `BYP` cap) → `AVDD` (`4.7 µF` + `100 nF`), `VBAT_LDD` (`10 µF` + `100 nF`), `VBAT_RX` (`10 µF` + `100 nF`).
    - `+1V8_LIDAR` (`RT9013-18GB`) → `IOVDD` (`1 µF` + `100 nF`) and sensor-side `1.8 V` level translators.
    - `+1V2_LIDAR` (`RT9080-12GJ5`, 600 mA) → `DVDD` (`4.7 µF` + `100 nF`).

## 2. Verified Active & Connector BOM

| Ref | Function | MPN | Manufacturer | Fab Part Code | Type | Package |
|---|---|---|---|---|---|---|
| U1 | Dual-core RISC-V MCU (32MB PSRAM, v3.0+) | `ESP32-P4NRW32X` | Espressif Systems | `C9900284243` | Extended (Consign/Preorder) | QFN-104 (10×10 mm) |
| U2 | 16 MB QSPI NOR Flash | `W25Q128JVSIQ` | Winbond Elec | `C97521` | Basic | SOIC-8-208mil |
| U3 | 3D dToF 54×42 Zone LiDAR Sensor (Bare OLGA) | `VL53L9CXV0VE/1` | STMicroelectronics | — (Tier-1 / Consign) | DNP/Consign | OLGA-42 (12.83×6.10×4.64 mm) |
| U4 | USB-C PD 3.0 Sink Controller (I²C `0x08`) | `HUSB238_002DD` | Hynetek | `C7471904` | Extended | DFN-10-1EP (3×3 mm) |
| U5 | 28V → 5.0V 8A Synchronous Buck | `SY8368AQQC` | Silergy Corp | `C207642` | Extended | QFN-12 (3×3 mm custom) |
| U6 | +5V → +3.3V 2A Synchronous Buck | `TLV62569DBVR` | Texas Instruments | `C141836` | Extended | SOT-23-5 |
| U7 | +3.3V → +VDD_HP Core Buck (v3.0+ DCDC) | `TLV62569DBVR` | Texas Instruments | `C141836` | Extended | SOT-23-5 |
| U8 | Panel Current/Power Monitor (I²C `0x40`) | `INA226AIDGSR` | Texas Instruments | `C49851` | Extended | VSSOP-10 (MSOP-10) |
| U9 | +3.3V Ultra-Low-Noise LiDAR LDO (`AVDD/VBAT`) | `LDK130M33R` | STMicroelectronics | `C2969807` | Extended | SOT-23-5 |
| U10 | +1.8V Low-Noise LiDAR LDO (`IOVDD`) | `RT9013-18GB` | Richtek | `C22435116` | Extended | SOT-23-5 |
| U11 | +1.2V 600mA Low-Noise LiDAR LDO (`DVDD`) | `RT9080-12GJ5` | Richtek | `C23380884` | Extended | SOT-23-5 |
| U12 | LiDAR I²C/I3C 1.8V↔3.3V Level Translator | `PCA9306DCUR` | Texas Instruments | `C33196` | Extended | VSSOP-8 (2.3×2 mm) |
| U13–U16 | LiDAR Control/Clock 1.8V↔3.3V Translators (`XSHUT`, `SYNC_IN`, `AP_CLK`, `INTR`) | `74LVC1T45W6-7` | Diodes Incorporated | `C168856` | Extended | SOT-23-6 |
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
| J5 | HUB75 16-Pin Shrouded Box Header | `PZ254V-12-16P` | — | `C492425` | Extended | IDC-Header 2×08 P2.54mm |
| J6 | 20-Pin GPIO/UART/I²C Expansion Header | `LAIL-PZ2.54-10PX2-L` | — | `C54950615` | Extended | PinHeader 2×10 P2.54mm |
| SW1, SW2 | Tactile Switches (`RESET`, `BOOT`) | `TS-1187A-B-A-B` | XKB Connection | `C318884` | Basic | SMD 5.1×5.1 mm |
