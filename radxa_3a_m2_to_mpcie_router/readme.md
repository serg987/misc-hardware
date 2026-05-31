# Radxa Rock 3A — M.2 to Mini PCIe Breakout Board and OpenWRT Travel Router

A breakout board for the Radxa Rock 3A SBC that adds a Mini PCIe slot, enabling the board to be used as a capable
open-source travel router with two independent Wi-Fi chips and a 3D-printed enclosure.

![Assembled Enclosure](media/assembled_enclosure.jpg)

## Table of Contents

- [Motivation](#motivation)
- [Hardware](#hardware)
- [3D Enclosure](#3d-enclosure)
- [Flashing OpenWRT](#flashing-openwrt)
- [Initial OpenWRT Setup](#initial-openwrt-setup)
- [Known Issues / To-Do](#known-issues--to-do)

---

## Motivation

There are not many affordable yet capable travel routers that provide true network isolation with two separate Wi-Fi
chips — one for WAN and one for LAN. Most commercially available options also run closed-source firmware.

This project is a simple breakout board for the Radxa Rock 3A that turns it into a travel router, complete with a
3D-printed enclosure.

**Why Radxa ROCK 3A?**

1. Supported in mainline OpenWRT
2. Still relatively affordable
3. Capable of running additional services (AdGuard Home, Tailscale)
4. Two independent M.2 slots — Key E and Key M

---

## Hardware

The M.2 Key E slot works out of the box and accepts any 2230 Wi-Fi card. However, the M.2 Key M slot on the bottom of
the board is not usable without an adapter. Since most access-point-grade Wi-Fi cards use Mini PCIe, this project
provides that adapter.

**PCB notes:**

- All discrete components are 0603.
- Check the Wi-Fi card pinout for 3.3V supply requirements.
- Optional 0Ω resistors are included for supplying 3.3V to custom Mini PCIe pins.

![Schematics](media/schematics.PNG)

The Radxa Rock 3A has a dedicated 3.3V supply capable of up to 4A, so even cards with power amplifiers can be used.
Check the datasheet of your chosen card to ensure total current draw stays within that limit.

For this build, an Intel 8265 on the Key E slot and an MT7612E Mini PCIe card with two amplifiers were used.
**Heatsinks on all chips are strongly recommended.**

![PCB Bottom](media/bottom_pcb.JPG)

![PCB Top](media/top_pcb.JPG)

### PCB Manufacturing
The KiCad project and Gerber files can be found in the `/kicad_project` directory. The board **must be manufactured
at 0.8 mm thickness** — this is required for correct mechanical fit within the enclosure and proper clearance with
the host board. Standard 1.6 mm boards will not fit.
You can order the board directly from PCBWay using this
[shared project link](https://www.pcbway.com/project/shareproject/Radxa_Rock_3A_M_2_to_Mini_PCIe_Breakout_Board_7f4a87e9.html).

---

## 3D Enclosure

Three OpenSCAD files are included:

- **Mini PCIe bracket** — holds the top section of the Wi-Fi card in place.
- **PCB spacer** — mounts the new breakout board (four required).
- **Enclosure** — the main housing; uses M2.6 screws.

---

## Flashing OpenWRT

> **Note:** If the SBC is brand new, boot any OS (the official Radxa build works) from an SD card first.
> Writing directly to eMMC from RKDevTool without this step may cause errors.
> If the board was previously used, you can alternatively mount the eMMC, create a partition, and format it from there.

### Install RKDevTool (Windows)

Follow the [Radxa RKDevTool guide](https://docs.radxa.com/en/compute-module/cm5/radxa-os/low-level-dev/rkdevtool)
to install the tools on Windows.

> **Use RKDevTool version 2.96.**
> To change the interface language to English, open `config.ini` and set `Selected = 2` under the `Language` option.

### Flashing Steps

1. Disconnect power from the board.
2. Remove the SD card and insert the eMMC module.
3. Connect the **top USB 3.0 Type-A (blue)** port of the Radxa Rock 3A to your PC using a USB-A to USB-A cable
   (a USB-C to USB-A adapter can also be used).
4. Short the following pins simultaneously:
   - Pins 1–2 on the 3-pin connector near the vertical FPC connector.
   - The two through-holes near the RK SoC (use tweezers).
5. Power up the board by connecting 5V to the USB-C power input. Connect the PC cable first, then apply power.
6. Remove the right yellow jumper cap (use tweezers); keep the left yellow jumper cap in place.
7. Start RKDevTool — it should display **"Found one MASKROM Device"**.
8. Select `rk356x_spl_loader_ddr1056_v1.10.111.bin` as the loader.
9. Select your OpenWRT image for eMMC.
10. Enable **both** checkboxes (loader + eMMC).
11. Select **"Write by Address"**.
12. Click **Run** and wait until progress reaches 100%. The board will reboot automatically.

---

## Initial OpenWRT Setup

After the initial flash, only the LAN port is functional. Wi-Fi card drivers need to be installed, which requires
internet access. To bootstrap connectivity:

1. Connect a laptop or PC to the LAN Ethernet port.
2. SSH into the router: `ssh root@192.168.1.1` (default login: `root`, no password).
3. Temporarily switch LAN to DHCP client mode so the router can reach the internet via your existing network:

```sh
uci set network.lan.proto='dhcp'
uci commit network
/etc/init.d/network restart
```

4. Connect the LAN port to your existing network — it will obtain an IP address and have internet access.
5. Run a full package upgrade:

```sh
opkg update && opkg upgrade
```

6. Expand the root filesystem to use the full eMMC capacity by following the
   [OpenWRT expand root guide](https://openwrt.org/docs/guide-user/advanced/expand_root).

The board will reboot, after which you can install Wi-Fi drivers and configure all additional software.

---

## Known Issues / To-Do

- **LED** on the breakout board has not been tested.
- **3D enclosure** may need minor tuning (functional as-is):
  - Printing with PETG results in a tighter fit.
  - Slight tightness around the HDMI port area.
