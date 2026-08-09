# Raspberry Pi CM Cluster

> **Status: unfinished / abandoned.** Kept as a reference base for other projects rather than for reuse as-is.

## Motivation and why it stopped

This was meant to be a compact 4-node cluster built on Raspberry Pi Compute Modules, with one control node and
three dependent (compute) nodes. Development stopped mainly because **Raspberry Pi CM pricing** made the project
not worth continuing — there's little sense in building this specific cluster at current CM prices. The design may
still be a useful starting point for other, unrelated projects (capacitive-coupled Ethernet switch, PCI-E-style
board-to-board connector, CM carrier boards, USB flashing mux, etc.).

No further development is planned at this time.

## Design overview

- 4x Raspberry Pi CM: 1 control node + 3 dependent nodes.
- All 4 CMs connect through a 1 Gb Ethernet switch (RTL8367S-CG) using **capacitive coupling** instead of
  transformers.
- The control node has I/O expansion via a PCF8574, used for bit-banging to reset and flash the other modules.
- A USB switch (two FSUSB42MUX) lets the control node select which module is connected for flashing.
- Each CM, including the control one, may have an M.2 Key-M socket (PCI-E) and an SD card slot.
- A POE module and a 3.3V buck converter are included for power.
- The design is split across **two 2-layer PCBs, each under 100x100 mm**, to take advantage of cheap PCB fab
  pricing tiers at that size.
- The two PCBs connect via a PCI-E-style 64-pin straddle connector, carrying power, Ethernet, USB, and I2C
  (for the PCF8574 control lines) only.
- Due to size constraints, not every CM has an SD card slot and M.2 socket populated on the PCBs.

## Current state

- **Control PCB** (1 CM): routed, fabricated, and briefly tested.
- **Compute PCB** (3 dependent CMs): mostly routed; still missing USB lines/switch and the PCF8574 with its
  control lines.

### Confirmed working

- RTL8367S-CG switch on the control PCB — 1 Gb link confirmed achievable over capacitive coupling.
- M.2 connection on the control board.
- DC buck converter.
- FSUSB42MUX as a USB 2.0 switch — checked in general (bench), not yet validated on the boards themselves.

### Not tested

- The PCF8574-based control of the other CMs (reset/flash bit-banging) — needs both hardware bring-up and
  software support.
- SD card lines.

## KiCad project

The KiCad project is in [`kicad_project/`](kicad_project/). It's a single project (`rpi_cm_cluster_main`) covering
both physical boards: the root schematic instantiates the `Compute module` sheet four times (one control instance
plus three dependents), and the two ~100x100 mm board outlines are laid out together in the one `.kicad_pcb`.
