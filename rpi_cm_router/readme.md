# Raspberry Pi CM Router — CM5 Carrier with a PCIe Slot for an Enterprise NIC

A Raspberry Pi Compute Module 5 carrier board built as a wired OpenWRT router. It is PoE-powered and has a
straddle-mount PCIe connector, so a full-size enterprise NIC (here, a 4-port HP NC365T / Intel 82580) lies flat
next to the carrier in the same plane. It comes with a 3D-printed enclosure and a full OpenWRT setup guide from
the first power-on.

![Assembled router in the enclosure](media/enclosure_title.jpg)

## Table of Contents

- [Motivation](#motivation)
- [Hardware](#hardware)
- [CM Connector Soldering Stencil](#cm-connector-soldering-stencil)
- [3D Printed Enclosure](#3d-printed-enclosure)
- [KiCad Project](#kicad-project)
- [OpenWRT Setup from the First Power-On](#openwrt-setup-from-the-first-power-on)
- [Appendix: Raspberry Pi OS on eMMC](#appendix-raspberry-pi-os-on-emmc)
- [Known Issues / Limitations](#known-issues--limitations)

---

## Motivation

Truly open-source routers with decent performance at a reasonable price are hard to find.

- **Raspberry Pi boards and CM4/CM5 modules are supported in mainline OpenWRT.** They have more than enough
  performance to run a base router plus several extra services. 
- **An enterprise NIC is a cheap, neat option.** Used Intel I350/82580-family cards (such as the HP NC365T) cost
  little and are well supported. That gives you quality networking hardware instead of the random cheap NICs
  found in many mini-PCs.
- **The slot is not limited to NICs.** The board works with any PCIe card.

**Why a Compute Module and not a full Raspberry Pi?**

1. It is cheaper.
2. There are no extra exposed connectors you don't need (HDMI, etc.).
3. The carrier PCB and the PCIe card sit at the same level on the straddle-mount connector. The device looks
   like professional hardware rather than a Raspberry Pi with several stacked hats.

---

## Hardware

![Carrier board and NIC, top view](media/pcbs_top_view.jpg)

This board has been tested and currently works with a CM5 module in a real setup.

**Main components (2-layer, 1.6 mm PCB):**

- **Compute module**: Raspberry Pi CM5 (both 100-pin board-to-board connectors).
- **Native Ethernet**: a 1 Gb RJ45 magjack (LINK-PP LPJG0926HENL) with PoE center taps. The data lines have
  SRV05-4 ESD protection.
- **PoE power**: a 30 W, 12 V PoE module (RT5400(B) type) takes power from the native port.
- **Power rails**:
  - Two FR9889 buck converters generate 5 V and 3.3 V from the 12 V rail.
  - Three 470 µF bulk capacitors smooth the input.
  - The 3.3 V rail is always on.
- **PCIe**: an Amphenol 10069690 straddle-mount PCIe connector.
  - Only the x1 lane is wired, but the footprint has holes for x4 pins, so standard x4 cards fit.
  - It supplies the card with 12 V and 3.3 V.
- **USB**: a stacked dual USB3-A connector, powered through an RT9742 load switch.
- **USB-C "RPiBOOT USB only"**: used only for flashing the eMMC.
  - When power is present on it, a TPS2116DRL power mux pulls `nRPIBOOT` low.
  - The SoC then enters USB boot mode automatically, with no jumper needed.
- **microSD slot**: for CM5 Lite modules without eMMC. The circuit comes from the official Raspberry Pi IO board.
- **Connectors**: JST-SH connectors for the CPU fan (4-pin) and the RTC battery (2-pin, 3 V).
- **Other**: activity LED, four 3 mm mounting holes, and vent holes under the PoE module.

![Carrier board with the CM5 mounted](media/pcb_top_cm_mounted.jpg)

**Performance.** The CM5 runs the NIC over a single PCIe 2.0 lane. That is enough for full 1 Gb traffic between
two NIC ports (tested). It is not enough to load all four NIC ports at 1 Gb at the same time.

**Power consumption** (measured at the PoE input under iperf3 load):

| Load                                       | Power  | Current |
|--------------------------------------------|--------|---------|
| Idle                                       | 3.10 W | 0.25 A  |
| WAN only (native port)                     | 4.95 W | 0.41 A  |
| LAN only (1 NIC port)                      | 4.63 W | 0.38 A  |
| LAN ↔ WAN (1 NIC port + native)            | 5.00 W | 0.41 A  |
| LAN ↔ LAN (2 NIC ports)                    | 5.56 W | 0.46 A  |
| LAN ↔ CM5 and LAN ↔ WAN at the same time   | 7.17 W | 0.60 A  |

**CM4 compatibility.** The board should also work with a CM4, but this has not been tested. From the schematic
notes:

- USB3 is not available.
- The fan tacho and PWM signals must be disconnected on the fan cable.
- R10 does not have to be fitted.
- J5 is not needed (the CM4 has no RTC battery support).

**Unrouted schematic sheet.** The schematic also has a `usb_power` sheet with a CH224K USB-PD sink and a 12 V
barrel jack as an alternative power input. It is excluded from the board and is not on the current PCB.

---

## CM Connector Soldering Stencil

The two 100-pin CM connectors must be placed precisely relative to each other. A 3D-printed holder
(`3d_models/CM5_connector_stencil_big.scad`) solves this:

1. Screw the holder to the PCB through the CM mounting holes.
2. It holds both connectors in place and aligned while you solder them.

The photo shows the stencil in use on another CM carrier. The same stencil fits this board.

![Connector stencil in place](media/stencil_placement.jpg)

---

## 3D Printed Enclosure

`3d_models/RPiCMRouter_enclosure.scad` is a base and lid that house both the carrier board and the NIC.

- **Openings**: cutouts for the RJ45, stacked USB3, LED, the side "BOOT" USB-C and the NIC's 4 RJ45 ports.
- **Port labels**: 0 for the native PoE port, 1–4 for the NIC ports.
- **Vents**: above and below the CM, the PoE module and the NIC heatsink.
- **Screws**:
  - Everything is fastened with M2.5–M2.6 self-tapping screws.
  - One NIC hole on the HP NC365T is only 2 mm, so it uses an M1.7 screw.

![Boards installed in the enclosure base](media/pcbs_bottom_view_in_enclosure.jpg)

**Build notes:**

- **YAPPgenerator dependency**: the file uses
  [YAPPgenerator](https://github.com/mrWheel/YAPP_Box) **v3.3.8 or newer** via
  `include <YAPPgenerator_v3.scad>`. Put `YAPPgenerator_v3.scad` next to the file or in your OpenSCAD library
  path.
- **Choosing which part renders**: set `printBaseShell` / `printLidShell` to choose the part to render.
- **Vent cutouts**: the vent cutouts are very slow to render. Keep them commented out while editing and
  uncomment them only before exporting.
- **OpenSCAD setting**: go to *Edit → Preferences → Advanced* and raise *Turn off rendering at* to `1000000`.
  Otherwise the model will not render.

---

## KiCad Project

The KiCad 9 project is in [`kicad_project/`](kicad_project/):

- `rpi-cm5-router.kicad_pro` / `.kicad_sch` / `.kicad_pcb`: the main project. `usb_power.kicad_sch` is its
  sub-sheet.
- `CM5IO.kicad_sym`, `user_lib.kicad_sym`: the project symbol libraries.
- `user_lib_footprints/`: the project footprint library.
- `bom.csv`: the bill of materials.

The PCB refers to `CM5IO.3dshapes/` 3D models for the CM connector and the stacked USB3 connector. These are not
included, so those parts will be missing from the 3D viewer.

---

## OpenWRT Setup from the First Power-On

This guide takes the board from a blank eMMC to a working LAN, with the drivers for the PCIe NIC and USB3
installed. It was tested with **OpenWRT 25.12.5**. That release replaced `opkg` with `apk` as the package
manager; see [A note on apk](#a-note-on-apk).

> **Board quirk:** the USB-C port is for flashing only. Whenever it has power, `nRPIBOOT` is pulled low and the
> SoC goes into USB boot mode instead of booting from eMMC. The board therefore cannot boot normally while the
> flashing cable is connected, and PoE is the only power source for a normal boot.

### Prerequisites

- **A Linux host machine.** Windows does not handle the CM5's USB boot mode reliably. Use a Linux machine or VM.
- **A USB-A to USB-C cable.** A USB-C to USB-C cable does not work for this; the host side must be USB-A.
- **A PoE power source** (injector or switch) for normal boots. The flashing cable can't power the board.
  - For step 3, the PoE source must be isolated, or at least on a segment with no `192.168.1.0/24` traffic and no
    DHCP server of its own. Otherwise it will conflict with the router's default address and DHCP server.
  - For step 4, it must have a path to your real network.

### 1. Install rpiboot (USB boot driver) on the host

`rpiboot` loads the eMMC storage driver onto the CM5 over USB. The host then sees the eMMC as a regular block
device. Build it from source:

```sh
sudo apt install git libusb-1.0-0-dev pkg-config build-essential
git clone --recurse-submodules --shallow-submodules --depth=1 https://github.com/raspberrypi/usbboot
cd usbboot
make
```

Connecting the flashing cable puts the board into USB boot mode (no jumper needed):

1. Connect the CM5's USB-C port to the host with the USB-A to USB-C cable.
2. Run the tool:

```sh
sudo ./rpiboot
```

3. Confirm that the eMMC shows up as a block device:

```sh
lsblk
```

It should appear as an `sdX` disk. Double-check which disk it is, because the next step writes to it with `dd`.

### 2. Flash the OpenWRT image

Find the current image link for the CM5 on the
[OpenWRT hardware table](https://openwrt.org/toh/hwdata/raspberry_pi_foundation/raspberry_pi_foundation_raspberry_pi_5_compute_module_5),
then download and write it:

```sh
wget https://downloads.openwrt.org/releases/25.12.5/targets/bcm27xx/bcm2712/openwrt-25.12.5-bcm27xx-bcm2712-rpi-5-squashfs-factory.img.gz
gzip -d openwrt-25.12.5-bcm27xx-bcm2712-rpi-5-squashfs-factory.img.gz

# double-check the target device from lsblk above — this is destructive
sudo dd if=openwrt-25.12.5-bcm27xx-bcm2712-rpi-5-squashfs-factory.img of=/dev/sdX bs=4MiB
```

Disconnect the flashing cable. This releases `nRPIBOOT`.

### 3. Switch the native port to a DHCP client

Until the NIC drivers are installed, the board has only one usable Ethernet port, and installing the drivers
needs internet access. One option is to turn the port into a WAN and open the firewall for remote access. That
exposes the router unnecessarily, and the rules are easy to forget.

Instead, switch the port to a DHCP client. The next time it is connected to your real network, it gets an address
like any other device:

1. Power the board from a PoE source that is isolated (see the prerequisites). It boots with the default config:
   the native port is `lan`, with a static `192.168.1.1` and the DHCP server enabled.
2. Connect a PC to the same switch. It gets an address from the router's default DHCP server.
3. Browse to `http://192.168.1.1` and log in to LuCI (`root`, no password).
4. Go to **Network → Interfaces**, edit **LAN**, change **Protocol** to **DHCP client**, then click
   **Save & Apply**.

### 4. Bring the router online

1. Power the board from the PoE source that has a path to your internet-connected network. It boots in DHCP
   client mode on the native port and gets an address from that network.
2. Find the address in your upstream router's DHCP lease list, or scan the subnet.
3. SSH in (`root`, no password):

```sh
ssh root@<leased-ip>
```

4. Back up the network config so that step 7 can restore it:

```sh
cp /etc/config/network /etc/config/network.backup
```

All the remaining setup happens in this SSH session.

### 5. Update packages and expand the root filesystem

```sh
apk update
apk add parted losetup resize2fs blkid
wget -U "" -O expand-root.sh "https://openwrt.org/_export/code/docs/guide-user/advanced/expand_root?codeblock=0"
chmod +x expand-root.sh
. ./expand-root.sh
sh /etc/uci-defaults/70-rootpt-resize
```

These commands resize the root partition and filesystem to use the full eMMC. The board reboots twice during
the process. See [OpenWRT's expand-root guide](https://openwrt.org/docs/guide-user/advanced/expand_root) for
details.

### 6. Install NIC and USB3 drivers

SSH back in after the reboots and install the drivers for the add-on hardware:

```sh
apk update

# USB3 (for USB3 storage/flash drives on the board's USB3 ports)
apk add kmod-usb-xhci-hcd kmod-usb3 usbutils

# Intel 82580/I350-family PCIe NIC
apk add kmod-igb pciutils

reboot
```

### 7. Restore the native port as LAN

Once the drivers are installed, you no longer need the bootstrap DHCP client. Use the backup from step 4 to make
the native port the router's LAN again (static IP and DHCP server):

```sh
cp /etc/config/network.backup /etc/config/network
service network restart
```

Connect a PC directly to the native port and confirm that `192.168.1.1` is reachable again.

### 8. Verify the hardware

```sh
# NIC should be recognized
lspci

# with a USB3 flash drive inserted in each port, both should negotiate 5000M
lsusb -t

# LAN throughput check
apk add iperf3
# on the router (or another machine on the LAN):
iperf3 -s -B 192.168.1.1
# on a client on the LAN:
iperf3 -c 192.168.1.1 -P 4 -t 30
```

Throughput on the LAN link should be close to 1000 Mbit/s.

### 9. Final configuration

- Set a root password (`passwd`) before the router is exposed beyond a trusted bench network.
- Keep the PoE-powered native port as a LAN port connected to a PoE switch or injector.
- Use one of the NIC ports as the WAN. The upstream modem or fiber gateway normally does not provide PoE.
- Configure the remaining NIC ports and services in OpenWRT as usual.

### A note on apk

OpenWRT 25.x replaced `opkg` with `apk` (Alpine's package manager, with OpenWRT-specific behavior). The old
`opkg` commands map to `apk` as follows:

| opkg                  | apk                    |
|-----------------------|------------------------|
| `opkg update`         | `apk update`           |
| `opkg install <pkg>`  | `apk add <pkg>`        |
| `opkg remove <pkg>`   | `apk del <pkg>`        |
| `opkg list-installed` | `apk list --installed` |
| `opkg info <pkg>`     | `apk info <pkg>`       |

**Do not run `apk upgrade`** to upgrade all installed packages at once.

- Several packages (`hostapd-*`, `wpad-*`, `ucode-mod-*` and others) have dependency and conflict metadata that
  makes a blind bulk upgrade unsafe. It can leave the router broken.
- For full firmware upgrades, use Attended Sysupgrade (LuCI or the `owut` CLI).
- Installing individual packages with `apk add`, as in this guide, is safe.

---

## Appendix: Raspberry Pi OS on eMMC

Instead of OpenWRT, you can flash a regular Raspberry Pi OS Lite image in the same way. Run `rpiboot` and use
`lsblk` as in [step 1](#1-install-rpiboot-usb-boot-driver-on-the-host), then write the image:

```sh
wget https://downloads.raspberrypi.com/raspios_lite_arm64/images/raspios_lite_arm64-2025-10-02/2025-10-01-raspios-trixie-arm64-lite.img.xz
xz -d 2025-10-01-raspios-trixie-arm64-lite.img.xz
sudo dd if=2025-10-01-raspios-trixie-arm64-lite.img of=/dev/sdX bs=4MiB
```

Raspberry Pi OS has no default user and SSH is disabled, so you have to set both up on the boot partition.

1. If the new partitions don't show up in `lsblk`, reconnect the board and run `rpiboot` again.
2. Create the user and enable SSH:

```sh
sudo mkdir -p /mnt/rpi-boot
sudo mount -o rw /dev/sdX1 /mnt/rpi-boot

# create user "pi" with password "pi" — change both
USERNAME="pi"
P1="pi"
HASH="$(printf '%s' "$P1" | openssl passwd -6 -stdin)"
printf '%s:%s\n' "$USERNAME" "$HASH" | sudo tee /mnt/rpi-boot/userconf.txt >/dev/null
unset P1 HASH

# enable SSH
sudo touch /mnt/rpi-boot/ssh

sync
sudo umount /mnt/rpi-boot
```

---

## Known Issues / Limitations

The board works, but it has some flaws. For these reasons, the PCB is not published on any PCB fab.

- **Compute Module pricing.** Before the latest CM price increase, the full BOM with a 4 GB / 32 GB CM5 came in
  under $100. It no longer does, so continuing the project makes little sense.
- **Untested nRPIBOOT power switch.** This PCB revision uses a TPS2116DRL power mux to drive `nRPIBOOT` from the
  USB-C port. It has not been tested on this board, although the same circuit worked well on other boards.
- **Hard first setup.** The USB-C flashing port is convenient and saves components. However, it can't power a
  normal boot, so the initial setup needs a PoE injector. A separate +12 V barrel jack input would make this
  easier.
- **Cooling.**
  - A 30 W, 12 V PoE module is enough to power the whole system, but it gets very hot and needs a fan.
  - There is no fan for the PoE module on the PCB or in the enclosure.
  - Fans for the CM and the NIC, or one large fan for everything, would also be good to add.
- **CM4** should work but has never been tested.
- **The SD card circuit** was taken from the official Raspberry Pi IO board but has never been tested.
