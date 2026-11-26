# `lidar_dev` — `STEVAL-VL53L9` (`54×42` 3D dToF LiDAR) + `ESP32-P4` + `HUB75` Controller (Rev 1.2)

4-layer hardware controller pairing STMicroelectronics' **`STEVAL-VL53L9`** (`VL53L9CX` 2,268-zone 3D direct-Time-of-Flight LiDAR evaluation module over MIPI CSI-2) with an **`ESP32-P4NRW32X`** (`400 MHz` dual-core RISC-V + `32 MB` PSRAM + `16 MB` QSPI Flash), USB-C PD 3.0 `8 A` buck power stage, `INA226` real-time panel current telemetry, and a `5 V`-buffered **`HUB75`** RGB LED matrix driver supporting both standard `ABCDE` and `7262` (`DP7262`/`FM7262`) `P3` `64×64` panels.

![Isometric 3D Render of lidar_dev](mfg/lidar_dev/iso_3d.png)

## Documentation & Design Files

- **[Wiring, Power & Port Connection Guide](docs/wiring_and_connections.md)** — Interactive Mermaid wiring diagrams, power-source setup (`USB-C PD` vs. `Aux 5 V`), connector polarities, `STEVAL-VL53L9` FFC/socket mounting, and full pinouts for `J1`–`J9`.
- **[Resolved BOM & Hardware Architecture](docs/bom_resolved.md)** — Power budget, noise isolation, and complete active/connector part list.
- **KiCad 10 Source Files:** [`boards/lidar_dev/lidar_dev.kicad_sch`](boards/lidar_dev/lidar_dev.kicad_sch) & [`boards/lidar_dev/lidar_dev.kicad_pcb`](boards/lidar_dev/lidar_dev.kicad_pcb) (`0` ERC violations, `0` DRC violations).
- **Manufacturing Package (`mfg/lidar_dev/`):**
  - Gerbers + Drills ZIP: [`mfg/lidar_dev/lidar_dev-gerbers.zip`](mfg/lidar_dev/lidar_dev-gerbers.zip)
  - BOM & Pick-and-Place CSVs: [`mfg/lidar_dev/bom.csv`](mfg/lidar_dev/bom.csv), [`mfg/lidar_dev/positions.csv`](mfg/lidar_dev/positions.csv)
  - PDFs & 3D STEP: [`mfg/lidar_dev/schematic.pdf`](mfg/lidar_dev/schematic.pdf), [`mfg/lidar_dev/pcb_layers.pdf`](mfg/lidar_dev/pcb_layers.pdf), [`mfg/lidar_dev/lidar_dev.step`](mfg/lidar_dev/lidar_dev.step)
