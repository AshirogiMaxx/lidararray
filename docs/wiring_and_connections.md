# Wiring, Power & Port Connection Guide — `lidar_dev` (Rev 1.2)

This guide shows how to connect power supplies, the **`STEVAL-VL53L9`** 3D dToF LiDAR evaluation module, a **`HUB75` RGB LED matrix panel** (standard `ABCDE` or `7262` `P3` `64×64`), USB cables, and expansion peripherals to the `lidar_dev` board.

![Top 3D View of lidar_dev](../mfg/lidar_dev/top_3d.png)

---

## 1. Complete System Wiring Diagram

```mermaid
flowchart LR
    subgraph EXT_PWR["1. Power Source (Choose Mode A or Mode B)"]
        PD["USB-C PD 3.0 Charger (20V 45W-65W) or PC USB-C (5V 3A)"]
        PSU5V["Optional External 5V DC Supply (5.0V 8A-12A via XT30)"]
    end

    subgraph HOST_PC["2. Host Computer (Flashing / Data)"]
        PC_JTAG["PC USB Port (Firmware Flash + Debug Console)"]
        PC_HS["PC USB 2.0 High-Speed Port (480 Mbps Point-Cloud Stream)"]
    end

    subgraph BOARD["lidar_dev Main Board (Rev 1.2)"]
        J1["J1: USB-C PD + USB-Serial-JTAG (Left Edge Top)"]
        J3["J3: AUX 5V IN XT30-M (Left Edge Bottom)"]
        OR_PWR["Auto Power Path: U4 HUSB238 + U5 8A Buck OR Q2 Ideal-Diode Aux 5V"]
        MON["R15 5mOhm + U8 INA226 Current Monitor + Q3 Panel Switch"]
        MCU["U1: ESP32-P4NRW32X Dual-Core 400 MHz RISC-V"]
        LDO_L["FB1 + U9 LDK130M33R Clean +3V3_LIDAR LDO"]
        J2["J2: USB-C High-Speed OTG (Bottom Edge)"]
        J4["J4: PANEL 5V OUT XT30-M (Top Edge Left)"]
        J7["J7: PANEL 5V OUT Screw Terminal (Top Edge Left)"]
        J5["J5: HUB75 2x8 Box Header (Top Edge Right)"]
        J8["J8: 22-Pin 0.5mm CSI-2 FFC ZIF (Bottom-Right)"]
        J9["J9: 1x8 2.54mm Support Socket (Bottom-Right)"]
        J6["J6: 2x10 GPIO / UART / I2C Header (Right Edge)"]
    end

    subgraph PANEL["3. RGB LED Matrix Panel (P3 64x64 HUB75)"]
        P_PWR["Panel 5V Power Input (VH-4P / Fork / XT30 Cable)"]
        P_HUB["Panel HUB75 DATA IN Port (JIN1, NOT DATA OUT)"]
    end

    subgraph LIDAR["4. STEVAL-VL53L9 Evaluation Module"]
        ST_J1["STEVAL J1: 22-Pin FFC Connector (Underside)"]
        ST_J2["STEVAL J2: 1x8 Male Header (Downward Pins)"]
    end

    PD -->|"USB-C Cable (Power + JTAG)"| J1
    PC_JTAG -.->|"Same Cable if Powered from PC"| J1
    PSU5V -.->|"Optional XT30-F Cable (5.0V DC)"| J3

    J1 --> OR_PWR
    J3 -->|"Auto-Disables U5 Buck"| OR_PWR
    OR_PWR -->|"+5V_SYS"| MON
    OR_PWR -->|"+5V_SYS -> +3V3 & +VDD_HP"| MCU
    OR_PWR -->|"+5V_SYS"| LDO_L

    MON -->|"Switched +5V_PANEL"| J4
    MON -->|"Switched +5V_PANEL"| J7
    J4 -.->|"Option 1: XT30 Cable"| P_PWR
    J7 -->|"Option 2: Bare / Fork Red +5V & Black GND Wires"| P_PWR

    MCU -->|"5V Buffered DMA (U17/U18 + JP1/JP2)"| J5
    J5 -->|"16-Pin 1:1 IDC Ribbon Cable"| P_HUB

    LDO_L -->|"+3V3_LIDAR (Pin 22)"| J8
    MCU -->|"MIPI CSI-2 + 12MHz AP_CLK + I2C + XSHUT/SYNC/INTR"| J8
    J8 <-->|"Included 22-Pin 0.5mm FFC Ribbon"| ST_J1
    J9 ---|"Plugs Mechanically (Centers Sensor at 195.5, 168.0)"| ST_J2

    PC_HS <-->|"Optional USB-C Data Cable"| J2
    J2 <--> MCU
    MCU <--> J6
```

---

## 2. Physical Port Map (Top View Orientation)

When looking straight down at the **top side** of `lidar_dev` (`116 × 84 mm`):

```text
      +-----------------------------------------------------------------------+
      | (H1)  [J7: -  +]  [J4: +  -]       [====== J5: HUB75 ======] JP1  (H2)|
      |        5V Screw    XT30 Out        16P Keyed Box (Notch UP)  JP2      |
      |                                                                 +---+ |
      | [J1]                                                            |   | |
      | USB-C                                                           |J6 | |
      | PD +                                                            |2x | |
      | JTAG                       [ U1: ESP32-P4 ]                     |10 | |
      |                                                                 |EXP| |
      |                                                                 +---+ |
      | [J3]  [-]                                                       [D3]  |
      | AUX   [+]                                     +---------------+ [D4]  |
      | 5V IN                                   [J8]  | STEVAL-VL53L9 | [D5]  |
      | XT30                                    22P   |  Optical Ctr  |       |
      |                                         FFC   | (195.5,168.0) |       |
      |                          [SW1]  [SW2]         |               |       |
      | (H3)                      RST   BOOT   [J2]   |  [J9: 1x8 ]   |  (H4) |
      +---------------------------------------USB-HS--+---------------+-------+
```

| Ref | Port / Control | Location | Connector Type | Purpose |
|---|---|---|---|---|
| **`J1`** | `USB_C_PD_JTAG` | Left edge (upper) | USB-C 16P | **Primary Power Input** (`20 V` USB-PD up to `40 W` / `8 A @ 5 V`, or `5 V / 3 A` USB) **+ ESP32-P4 Flashing & Serial/JTAG** |
| **`J3`** | `AUX_5V_IN` | Left edge (lower) | `XT30PW-M` (male pins inside shroud) | **Optional High-Current `5.0 V` DC Input** (up to `12 A`; overrides USB-PD buck automatically) |
| **`J4`** | `PANEL_5V_OUT` | Top edge (left) | `XT30PW-M` | **Switched `+5V_PANEL` Output** to RGB LED panel (monitored by `INA226` & switched by `Q3`) |
| **`J7`** | `PANEL_5V_TB` | Top-left corner | `5.08 mm` 2-pole screw terminal | **Switched `+5V_PANEL` Output** (wired in parallel with `J4` for stock bare-wire / fork-spade panel power cables) |
| **`J5`** | `HUB75_OUT` | Top edge (right) | Keyed `2×8` IDC box header (`DC3-16P`) | **5 V-Buffered `HUB75` Signal Output** (`1:1` 16-pin ribbon cable to panel `DATA IN`) |
| **`JP1`, `JP2`** | `D_SEL`, `E_SEL` | Top-right (beside `J5`) | 3-pad SMD solder jumpers | Factory bridged `1-2` (`220 Ω` protected `ADDR_D` / `ADDR_E`); supports both standard `ABCDE` and `7262` `P3` panels out of the box |
| **`J8`** | `STEVAL_CSI_22P` | Bottom-right (west of bay) | 22-pin `0.5 mm` bottom-contact ZIF | **`STEVAL-VL53L9` Electrical Interface** (MIPI CSI-2 + `12 MHz` `AP_CLK` + `3.3 V` I²C + `XSHUT`/`SYNC`/`INTR` + clean `+3V3_LIDAR`) |
| **`J9`** | `STEVAL_J2_MOUNT` | Bottom-right (south of bay) | `1×8` `2.54 mm` female socket | **`STEVAL-VL53L9` Mechanical Mount** (accepts `STEVAL` `J2` `1×8` pins; centers sensor at `(195.50, 168.00)`) |
| **`J2`** | `USB_C_HS_OTG` | Bottom edge | USB-C 16P | **480 Mbps High-Speed USB 2.0 Port** (data only; isolated VBUS so safe alongside external power) |
| **`J6`** | `GPIO_EXP` | Right edge | `2×10` `2.54 mm` pin header | `+5V_SYS`, `+3V3`, `GND`, `UART0`, `SYS_I2C`, and `GPIO16`–`GPIO23` |
| **`SW1`, `SW2`** | `RST`, `BOOT` | Bottom-center | SMD pushbuttons | `SW1` = Hardware Reset (`CHIP_PU`); hold `SW2` (`GPIO35`) while tapping `SW1` to force ROM download mode |
| **`D3`, `D4`, `D5`** | Status LEDs | Right edge (below `J6`) | `0603` LEDs | `D3` (Green) = `+5V_SYS` OK, `D4` (Green) = `+3V3` OK, `D5` (Red) = User `GPIO28` |

---

## 3. Power Supply Scenarios (How to Power the System)

> [!IMPORTANT]
> **Never feed more than `5.5 V` into `J3` (`AUX_5V_IN`)!** `J1` (USB-C PD) handles up to `20 V` because it goes through the onboard `28 V → 5.0 V` buck converter (`U5`), whereas `J3` feeds the `5.0 V` bus directly through reverse-polarity MOSFET `Q2` (clamped by `5.0 V` TVS diode `D2`).

### Power Decision Flowchart

```mermaid
flowchart TD
    START["Choose Your Power Setup"] --> Q_MODE{"How bright / how many LED panels?"}

    Q_MODE -->|"Single 64x64 P3 Panel (Normal Indoor Brightness <= 35W)"| MODE_A["Mode A: Single-Cable USB-C PD (Simplest)"]
    Q_MODE -->|"Full White 100% Brightness or Chained Panels (40W - 60W)"| MODE_B["Mode B: Aux 5V Bench/MeanWell Supply + USB Data"]
    Q_MODE -->|"Code / LiDAR Testing Only (Low Panel Brightness <= 10W)"| MODE_C["Mode C: Laptop USB-C Cable Only"]

    MODE_A --> A1["Plug 45W-65W 20V USB-C PD Charger into J1 (Leave J3 Empty)"]
    A1 --> A2["Connect Panel 5V Cable to J7 Screw Terminal (or J4 XT30)"]
    A2 --> A3["Onboard U5 Buck supplies regulated 5.0V up to 8A continuous"]

    MODE_B --> B1["Plug Regulated 5.0V (10A-12A) Supply into J3 XT30"]
    B1 --> B2["Q4 automatically shuts off U5 USB-PD Buck"]
    B2 --> B3["Plug Laptop USB-C into J1 (Flashing/Debug) or J2 (480 Mbps Data)"]
    B3 --> B4["Connect Panel 5V Cable to J7 Screw Terminal (or J4 XT30)"]

    MODE_C --> C1["Plug Laptop USB-C straight into J1"]
    C1 --> C2["INA226 (0x40) reads bus current so firmware caps panel PWM <= 2.5A"]
```

### Exact Polarity of Power Connectors (`J3`, `J4`, `J7`)

| Connector | Pin / Terminal Position (Viewing Board Top Side) | Net / Polarity | Wire Color Convention |
|---|---|---|---|
| **`J7`** (`5.08 mm` Screw Terminal, Top-Left) | **Left screw** (`x = 116.9 mm`) | **`GND` (`-`)** | **Black (`GND`)** |
| **`J7`** (`5.08 mm` Screw Terminal, Top-Left) | **Right screw** (`x = 122.0 mm`, next to `+` mark) | **`+5V_PANEL` (`+`)** | **Red (`+5 V`)** |
| **`J4`** (`XT30PW-M` Panel Out, Top-Left) | **Left pin** (`+` mark, flat side) / **Right pin** (`-` mark, chamfered side) | **Left = `+5V_PANEL`**, **Right = `GND`** | Mates with female `XT30-F` pigtail |
| **`J3`** (`XT30PW-M` Aux 5V In, Bottom-Left) | **Top pin** (`-` mark) / **Bottom pin** (`+` mark) | **Top = `GND`**, **Bottom = `+5.0 V IN`** | Mates with female `XT30-F` from `5.0 V` PSU |

> [!TIP]
> **Powering the RGB Matrix Panel through `J7` or `J4` is strongly recommended** over wiring the panel directly to an external power brick: `J4` and `J7` pass through the onboard **`5 mΩ` shunt + `INA226` power monitor (`I²C 0x40`)** and **`AO4407A` high-side switch (`GPIO13`)**, allowing `ESP32-P4` to keep the panel dark at boot (preventing power-up LED flashes) and measure live panel current.

---

## 4. Connecting the `STEVAL-VL53L9` LiDAR Module (`J8` + `J9`)

1. **Check the jumper on `STEVAL-VL53L9` before plugging in:**
   - Verify **`JP3` on `STEVAL-VL53L9` is on pins `1-2`** (`3.3 V` Host I/O — this is ST's factory default).
   - Leave `STEVAL-VL53L9`'s factory `0 Ω` resistors (`R23`, `R25`) untouched: `lidar_dev` automatically supplies the required `12.000 MHz` reference clock on `AP_CLK` (`J8` Pin 18 from `ESP32-P4` `GPIO11`).
2. **Connect the 22-pin `0.5 mm` FFC Ribbon Cable (`J8` ↔ `STEVAL J1`):**
   - Use the **stock 22-pin `0.5 mm` FFC cable** included in the `STEVAL-VL53L9` box.
   - Gently flip open the dark brown actuator latch on **`J8`** (`(177.6, 162.5)`), slide the FFC cable in with the **metal contacts facing DOWN toward the green `lidar_dev` PCB** (blue stiffener facing **UP**), and press the latch closed.
   - Insert the other end into **`J1`** on the underside of `STEVAL-VL53L9` and close its latch.
3. **Seat `STEVAL-VL53L9` onto `J9` (`1×8` Socket):**
   - Align `STEVAL-VL53L9`'s downward `1×8` male pin header (`J2`) with **`J9`** at the bottom-right edge (`J9 MOUNT`) so the `VL53L9CX` sensor faces **UP** directly over the **`OPTICAL CTR` crosshair `(195.50, 168.00)`**, and press gently down until seated.

### `J8` 22-Pin CSI-2 FFC Pinout Reference

| `J8` Pin | Signal | `ESP32-P4` Pin / Source | Notes |
|---|---|---|---|
| `1, 4, 7, 10, 13, 16, 19, MP` | `GND` | `GND` | Shield & differential return grounds |
| `2` | `STEVAL_CSI_D0_N` | `U1.42` (`CSI_D0_N` via `R36` `0 Ω`) | MIPI CSI-2 Data Lane 0 (`-`) |
| `3` | `STEVAL_CSI_D0_P` | `U1.43` (`CSI_D0_P` via `R35` `0 Ω`) | MIPI CSI-2 Data Lane 0 (`+`) |
| `5, 6, 14, 15` | `NC` | Unconnected | Unused 2nd lane / camera pins |
| `8` | `STEVAL_CSI_CLK_N` | `U1.45` (`CSI_CLK_N` via `R38` `0 Ω`) | MIPI CSI-2 Clock Lane (`-`) |
| `9` | `STEVAL_CSI_CLK_P` | `U1.44` (`CSI_CLK_P` via `R37` `0 Ω`) | MIPI CSI-2 Clock Lane (`+`) |
| `11` | `LIDAR_SYNC_3V3` | `U1.11` (`GPIO10`) + `R40` `10 kΩ` pull-up | External frame sync (idled High) |
| `12` | `LIDAR_INTR_3V3` | `U1.13` (`GPIO12`) + `R41` `10 kΩ` pull-up | Active-Low frame-ready interrupt |
| `17` | `LIDAR_XSHUT_3V3` | `U1.10` (`GPIO9`) | Active-High sensor enable (drive High to boot) |
| `18` | `STEVAL_APCLK` | `U1.12` (`GPIO11` via `R39` `22 Ω`) | `12.000 MHz` reference clock (`480 MHz SPLL / 40`) |
| `20` | `LIDAR_SCL_3V3` | `U1.8` (`GPIO8`) + `R44` `4.7 kΩ` pull-up | `3.3 V` I²C Clock (`VL53L9CX` @ `0x29`, EEPROM @ `0x55`) |
| `21` | `LIDAR_SDA_3V3` | `U1.7` (`GPIO7`) + `R43` `4.7 kΩ` pull-up | `3.3 V` I²C Data (use split `STOP` reads, no repeated-start!) |
| `22` | `+3V3_LIDAR` | `U9` (`LDK130M33R` ultra-low-noise LDO) | Clean ferrite-isolated `3.3 V` supply (`300 mA` rated) |

---

## 5. Connecting the `HUB75` RGB LED Matrix Panel (`J5` + `J7`/`J4`)

1. **Ribbon Signal Cable (`J5` → Panel `DATA IN`):**
   - Plug one end of the standard **16-pin IDC ribbon cable** (included with your RGB panel) into **`J5`** on `lidar_dev` (key tab engages the **North-facing notch** automatically).
   - Plug the other end into the shroud labeled **`IN` / `DATA IN` / `JIN1`** on the back of the RGB LED panel (look for the directional arrows printed on the back of the panel PCB — **do not** plug into `OUT` / `DOUT`).
2. **Panel 5 V Power Cable (`J7` or `J4` → Panel `VCC / GND`):**
   - Plug the `4-pin VH` white power plug (included with your RGB panel) into the `5V / GND` power header in the center of the panel.
   - Connect the **Red (`+5 V`)** wire(s) to **`J7` Right terminal (`+`)** and the **Black (`GND`)** wire(s) to **`J7` Left terminal (`-`)** — tighten both screws firmly.
   - Enable panel power in firmware by driving **`GPIO13` (`PANEL_PWR_EN`) HIGH** once your `HUB75` DMA driver is initialized.

> [!NOTE]
> **Standard `ABCDE` vs. `7262` Serial-Row `P3` `64×64` Panels (`JP1` & `JP2`):**
> Both panel types work **safely out of the box with zero hardware changes** because `R53`/`R54` hold `ADDR_D`/`ADDR_E` at `0 V` during reset and `R55`/`R56` (`220 Ω`) protect the `5 V` buffers if a `7262` panel grounds Pin 12 or Pin 8:
> - **For `7262` (`DP7262` / `FM7262`) `P3` panels:** Drive row serial clock on `ADDR_A` (`GPIO46`), row serial data on `ADDR_B` (`GPIO47`), row latch/BK on `ADDR_C` (`GPIO48`), and leave `GPIO49` (`ADDR_D`) & `GPIO45` (`ADDR_E`) LOW (`0`).
> - **For standard 5-bit binary `ABCDE` `1/32`-scan panels:** Drive binary row address `0..31` on `A..E` (`GPIO46, 47, 48, 49, 45`).

### `J5` `HUB75` (`2×8` Box Header) Pinout

| Odd Pin (Outer / North Row) | Signal (`ESP32-P4` GPIO) | Even Pin (Inner / South Row) | Signal (`ESP32-P4` GPIO) |
|---|---|---|---|
| **Pin 1** (`▽` Top-Right) | `R1` (`GPIO39`) | **Pin 2** | `G1` (`GPIO40`) |
| **Pin 3** | `B1` (`GPIO41`) | **Pin 4** | `GND` |
| **Pin 5** | `R2` (`GPIO42`) | **Pin 6** | `G2` (`GPIO43`) |
| **Pin 7** | `B2` (`GPIO44`) | **Pin 8** | `ADDR_E` (`GPIO45` via `R56` + `JP2`) |
| **Pin 9** | `ADDR_A` (`GPIO46`) | **Pin 10** | `ADDR_B` (`GPIO47`) |
| **Pin 11** | `ADDR_C` (`GPIO48`) | **Pin 12** | `ADDR_D` (`GPIO49` via `R55` + `JP1`) |
| **Pin 13** | `CLK` (`GPIO50`) | **Pin 14** | `LAT` (`GPIO51`) |
| **Pin 15** | `~OE` (`GPIO52`, pulled High at reset) | **Pin 16** | `GND` |

---

## 6. Expansion Header `J6` (`2×10`, `2.54 mm`) Pinout

Located along the right edge (`Pin 1` square pad is at Top-Left `(208.50, 111.50)`):

| Left Column (Odd Pins) | Signal | Right Column (Even Pins) | Signal |
|---|---|---|---|
| **Pin 1** (Square) | `+5V_SYS` | **Pin 2** | `+5V_SYS` |
| **Pin 3** | `+3V3` | **Pin 4** | `+3V3` |
| **Pin 5** | `GND` | **Pin 6** | `GND` |
| **Pin 7** | `UART0_TXD` (`GPIO37`) | **Pin 8** | `UART0_RXD` (`GPIO38`) |
| **Pin 9** | `SYS_SDA` (`GPIO4` — shared w/ `U4` `0x08` & `U8` `0x40`) | **Pin 10** | `SYS_SCL` (`GPIO5`) |
| **Pin 11** | `EXP_GPIO16` (`GPIO16`) | **Pin 12** | `EXP_GPIO17` (`GPIO17`) |
| **Pin 13** | `EXP_GPIO18` (`GPIO18`) | **Pin 14** | `EXP_GPIO19` (`GPIO19`) |
| **Pin 15** | `EXP_GPIO20` (`GPIO20`) | **Pin 16** | `EXP_GPIO21` (`GPIO21`) |
| **Pin 17** | `EXP_GPIO22` (`GPIO22`) | **Pin 18** | `EXP_GPIO23` (`GPIO23`) |
| **Pin 19** | `GND` | **Pin 20** | `GND` |

> [!WARNING]
> All `ESP32-P4` GPIOs on `J6` (`Pins 7–18`) are **`3.3 V` logic only** (not `5 V` tolerant).

---

## 7. Quick First-Power-Up Checklist

1. **Before plugging in power:** Visually confirm polarity on **`J7`** (`Left = Black GND`, `Right = Red +5V`) if an RGB panel power lead is attached, and confirm the 22-pin FFC cable at **`J8`** is seated squarely with contacts facing **down** (blue stiffener **up**).
2. **Plug USB-C into `J1`:** Verify both **`D3` (`+5V_SYS` Green)** and **`D4` (`+3V3` Green)** light up immediately (while the RGB matrix stays safely off until firmware sets `GPIO13 = HIGH`).
3. **Flash & Monitor over `J1`:** `ESP32-P4` enumerates directly on `J1` as a native USB-Serial-JTAG device (`idf.py -p <PORT> flash monitor`).
