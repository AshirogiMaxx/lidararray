#!/usr/bin/env bash
# Deterministic manufacturing & verification export pipeline for boards/lidar_dev
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJ_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
SCH="${SCRIPT_DIR}/lidar_dev.kicad_sch"
PCB="${SCRIPT_DIR}/lidar_dev.kicad_pcb"
OUT="${PROJ_ROOT}/mfg/lidar_dev"
GERB="${OUT}/gerbers"
CONVERT_POS="/Users/rubenponcemartinez/Library/Application Support/Backplane/hub/kistack/skills/export/scripts/convert_position.py"

rm -rf "${OUT}"
mkdir -p "${OUT}" "${GERB}"

echo "[1/8] Running strict Schematic ERC (errors + warnings)..."
kicad-cli sch erc \
  --output "${OUT}/erc.rpt" \
  --format report \
  --severity-warning \
  --severity-error \
  --exit-code-violations \
  "${SCH}"

echo "[2/8] Running strict 4-Layer PCB DRC (errors + warnings + schematic parity)..."
kicad-cli pcb drc \
  --output "${OUT}/drc.rpt" \
  --format report \
  --units mm \
  --severity-warning \
  --severity-error \
  --refill-zones \
  --schematic-parity \
  --exit-code-violations \
  "${PCB}"

echo "[3/8] Exporting Schematic PDF & Netlists..."
kicad-cli sch export pdf --output "${OUT}/schematic.pdf" "${SCH}"
kicad-cli sch export netlist --format kicadxml --output "${OUT}/netlist.xml" "${SCH}"
kicad-cli sch export netlist --format kicadsexpr --output "${OUT}/netlist.kicadsexpr" "${SCH}"

echo "[4/8] Exporting BOM CSV & Pick-and-Place Position CSV..."
kicad-cli sch export bom \
  --fields "Value,Reference,Footprint,LCSC,MPN,Manufacturer,QUANTITY" \
  --labels "Comment,Designator,Footprint,LCSC,MPN,Manufacturer,Quantity" \
  --group-by "Value,Footprint,LCSC,MPN" \
  --ref-delimiter "," \
  --ref-range-delimiter "" \
  --exclude-dnp \
  --output "${OUT}/bom.csv" \
  "${SCH}"

kicad-cli pcb export pos \
  --format csv \
  --units mm \
  --side both \
  --exclude-dnp \
  --output "${OUT}/positions_raw.csv" \
  "${PCB}"

python3 "${CONVERT_POS}" "${OUT}/positions_raw.csv" "${OUT}/positions.csv"

echo "[5/8] Exporting 4-Layer Gerbers, Excellon Drills, and Fab ZIP..."
kicad-cli pcb export gerbers \
  --output "${GERB}/" \
  --layers "F.Cu,In1.Cu,In2.Cu,B.Cu,F.Paste,B.Paste,F.SilkS,B.SilkS,F.Mask,B.Mask,Edge.Cuts" \
  --subtract-soldermask \
  --no-x2 \
  --check-zones \
  "${PCB}"

kicad-cli pcb export drill \
  --output "${GERB}/" \
  --format excellon \
  --excellon-units mm \
  --excellon-zeros-format decimal \
  --excellon-oval-format route \
  --excellon-separate-th \
  --drill-origin absolute \
  --generate-map \
  --map-format pdf \
  "${PCB}"

(cd "${GERB}" && zip -q -r "${OUT}/lidar_dev-gerbers.zip" .)

echo "[6/8] Exporting Copper/Silk Layer Check PDF..."
kicad-cli pcb export pdf \
  --output "${OUT}/pcb_layers.pdf" \
  --layers "F.Cu,In1.Cu,In2.Cu,B.Cu,F.SilkS,B.SilkS" \
  --common-layers "Edge.Cuts" \
  --mode-multipage \
  "${PCB}"

echo "[7/8] Exporting 3D STEP Assembly & Board Fit-Check STEP..."
kicad-cli pcb export step \
  --force \
  --subst-models \
  --no-dnp \
  --output "${OUT}/lidar_dev.step" \
  "${PCB}" || [ -s "${OUT}/lidar_dev.step" ]

kicad-cli pcb export step \
  --force \
  --board-only \
  --cut-vias-in-body \
  --output "${OUT}/lidar_dev_board_only.step" \
  "${PCB}"

echo "[8/8] Rendering High-Resolution 3D Board Views (Top, Isometric, Bottom)..."
kicad-cli pcb render \
  --side top \
  --width 2200 --height 1600 \
  --quality high \
  --background opaque \
  --output "${OUT}/top_3d.png" \
  "${PCB}"

kicad-cli pcb render \
  --rotate "-35,0,25" \
  --perspective \
  --zoom 0.95 \
  --width 2200 --height 1600 \
  --quality high \
  --background opaque \
  --output "${OUT}/iso_3d.png" \
  "${PCB}"

kicad-cli pcb render \
  --side bottom \
  --width 2200 --height 1600 \
  --quality high \
  --background opaque \
  --output "${OUT}/bottom_3d.png" \
  "${PCB}"

echo "=== MANUFACTURING EXPORT COMPLETE: ${OUT} ==="
ls -lh "${OUT}"
