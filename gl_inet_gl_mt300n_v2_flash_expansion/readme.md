# Expanding Flash Storage on GL.iNet GL-MT300N-V2

> [!CAUTION]
> This procedure involves desoldering and resoldering surface-mount ICs on a high-density PCB, as well as modifying kernel source code and writing raw data directly to flash memory. Proceed only if you are comfortable with SMD rework, Linux build systems, and low-level hardware tools. Mistakes may permanently damage your device. The author is not responsible for any damage or data loss resulting from following these instructions.

## Overview

The GL.iNet GL-MT300N-V2 ships with a 16 MB SPI NOR flash chip. While the MediaTek MT7628 SoC itself is capable, modern OpenWrt builds consume approximately 5.5 MB for the firmware image alone, leaving only ~10 MB of usable user space. Upgrading to 32 MB or 64 MB flash provides substantially more headroom for packages, overlays, and persistent data.

**Upgrade options:**
- **32 MB (256 Mbit)** — A practical minimum that offers a useful improvement over stock.
- **64 MB (512 Mbit)** — Recommended; provides plenty of space for a comfortable OpenWrt setup.

**Key trade-off:** Because the flash layout is changed, OpenWrt must be compiled from source as a custom image. This means kernel modules must be selected and built in during the build phase — they cannot be installed later from the package repository as separate `.ko` files. User-space packages continue to work normally via `apk`.

---

## Table of Contents

1. [Dump the Original Flash](#1-dump-the-original-flash)
2. [Compile a Custom OpenWrt Image](#2-compile-a-custom-openwrt-image)
3. [Assemble the Full Flash Image](#3-assemble-the-full-flash-image)
4. [Flash the New IC with flashrom](#4-flash-the-new-ic-with-flashrom)
5. [Replace the Flash IC on the PCB](#5-replace-the-flash-ic-on-the-pcb)

---

## 1. Dump the Original Flash

Before touching any hardware, create a complete backup of the original flash contents. You will need the `u-boot`, `u-boot-env`, and `factory` partitions at minimum — the `factory` partition contains Wi-Fi calibration data and the device MAC address and **must not be lost**.

### 1.1 — Verify the partition layout

SSH into the router (OpenWrt default: `ssh root@192.168.8.1`) and check the MTD map:

```sh
cat /proc/mtd
```

Expected output:

```text
mtd0: 00030000 "u-boot"
mtd1: 00010000 "u-boot-env"
mtd2: 00010000 "factory"
mtd3: 00f90000 "firmware"
mtd4: ...       "kernel"       (sub-region of firmware)
mtd5: ...       "rootfs"       (sub-region of firmware)
mtd6: ...       "rootfs_data"  (sub-region of firmware)
mtd7: 00020000 "log"
```

> **Note:** The `log` partition (`mtd7`) may not be present on all units — this is normal.

### 1.2 — Dump the top-level partitions

Use the raw MTD device nodes (do **not** use `mtd4`, `mtd5`, or `mtd6` — they are logical sub-regions of `firmware` and would produce redundant or overlapping data):

```sh
cd /tmp

dd if=/dev/mtd0 of=mtd0-u-boot.bin
dd if=/dev/mtd1 of=mtd1-u-boot-env.bin
dd if=/dev/mtd2 of=mtd2-factory.bin
dd if=/dev/mtd3 of=mtd3-firmware.bin
dd if=/dev/mtd7 of=mtd7-log.bin     # skip if mtd7 does not exist
```

### 1.3 — Build the full flash image (optional but recommended)

Concatenate the partitions in flash order to produce a single binary that mirrors the original chip contents:

```sh
cat \
  mtd0-u-boot.bin \
  mtd1-u-boot-env.bin \
  mtd2-factory.bin \
  mtd3-firmware.bin \
  mtd7-log.bin \
  > fullflash_original.bin
```

Verify the resulting file is exactly 16 MiB:

```sh
wc -c fullflash_original.bin
# expected: 16777216
```

### 1.4 — Copy all dump files to the host machine

Transfer all individual partition dumps — not just the combined image — to your workstation. The individual files (`mtd0-u-boot.bin`, `mtd1-u-boot-env.bin`, `mtd2-factory.bin`) will be needed later when assembling the new flash image for the replacement chip:

```sh
scp root@<router-ip>:/tmp/mtd0-u-boot.bin .
scp root@<router-ip>:/tmp/mtd1-u-boot-env.bin .
scp root@<router-ip>:/tmp/mtd2-factory.bin .
scp root@<router-ip>:/tmp/mtd3-firmware.bin .
scp root@<router-ip>:/tmp/fullflash_original.bin .
```

> **Notes:**
> - The `factory` partition contains **Wi-Fi calibration data and the MAC address** — preserve it exactly as-is; do not modify or regenerate it.
> - The `u-boot-env` partition may be all `0x00` on some units — this is normal.
> - The `log` partition is often mostly `0xFF` — also normal.

---

## 2. Compile a Custom OpenWrt Image

Because the flash partition layout is changing, the kernel Device Tree Source (DTS) and image size limits must be patched before building. This produces a firmware image that correctly addresses the larger flash chip.

### 2.1 — Install build dependencies

A Linux host is required (Debian/Ubuntu recommended). Ensure at least 20–30 GB of free disk space:

```bash
sudo apt update
sudo apt install -y \
  build-essential clang flex bison g++ gawk \
  gcc-multilib g++-multilib gettext git libncurses-dev \
  libssl-dev python3 python3-distutils python3-setuptools \
  rsync swig unzip zlib1g-dev file wget subversion which
```

### 2.2 — Clone the OpenWrt source

```bash
git clone https://git.openwrt.org/openwrt/openwrt.git
cd openwrt
git checkout v25.12.2
```

### 2.3 — Update feeds

```bash
./scripts/feeds update -a
./scripts/feeds install -a
```

### 2.4 — Apply the flash layout patch

Place the appropriate patch file in the OpenWrt source root, then apply it. The patches below are verified against OpenWrt **v25.12.2**; other versions may require manual adjustment of the patch context lines.

**For 64 MB (512 Mbit) flash:**

```diff
diff --git a/target/linux/ramips/dts/mt7628an_glinet_gl-mt300n-v2.dts b/target/linux/ramips/dts/mt7628an_glinet_gl-mt300n-v2.dts
index e46865631e..40f37b2588 100644
--- a/target/linux/ramips/dts/mt7628an_glinet_gl-mt300n-v2.dts
+++ b/target/linux/ramips/dts/mt7628an_glinet_gl-mt300n-v2.dts
@@ -143,7 +143,7 @@
 			partition@50000 {
 				compatible = "denx,uimage";
 				label = "firmware";
-				reg = <0x50000 0xfb0000>;
+				reg = <0x50000 0x3fb0000>;
 			};
 		};
 	};
diff --git a/target/linux/ramips/image/mt76x8.mk b/target/linux/ramips/image/mt76x8.mk
index 50c8ed726f..30e6a865fb 100644
--- a/target/linux/ramips/image/mt76x8.mk
+++ b/target/linux/ramips/image/mt76x8.mk
@@ -282,7 +282,7 @@ endef
 TARGET_DEVICES += elecom_wrc-1167fs

 define Device/glinet_gl-mt300n-v2
-  IMAGE_SIZE := 16064k
+  IMAGE_SIZE := 64000k
   DEVICE_VENDOR := GL.iNet
   DEVICE_MODEL := GL-MT300N
   DEVICE_VARIANT := V2
```

**For 32 MB (256 Mbit) flash:**

```diff
diff --git a/target/linux/ramips/dts/mt7628an_glinet_gl-mt300n-v2.dts b/target/linux/ramips/dts/mt7628an_glinet_gl-mt300n-v2.dts
index e46865631e..40f37b2588 100644
--- a/target/linux/ramips/dts/mt7628an_glinet_gl-mt300n-v2.dts
+++ b/target/linux/ramips/dts/mt7628an_glinet_gl-mt300n-v2.dts
@@ -143,7 +143,7 @@
 			partition@50000 {
 				compatible = "denx,uimage";
 				label = "firmware";
-				reg = <0x50000 0xfb0000>;
+				reg = <0x50000 0x1fb0000>;
 			};
 		};
 	};
diff --git a/target/linux/ramips/image/mt76x8.mk b/target/linux/ramips/image/mt76x8.mk
index 50c8ed726f..30e6a865fb 100644
--- a/target/linux/ramips/image/mt76x8.mk
+++ b/target/linux/ramips/image/mt76x8.mk
@@ -282,7 +282,7 @@ endef
 TARGET_DEVICES += elecom_wrc-1167fs

 define Device/glinet_gl-mt300n-v2
-  IMAGE_SIZE := 16064k
+  IMAGE_SIZE := 32000k
   DEVICE_VENDOR := GL.iNet
   DEVICE_MODEL := GL-MT300N
   DEVICE_VARIANT := V2
```

Apply the patch:

```bash
git apply <your-patch-file.patch>
```

The patch modifies two files:
- The **DTS** file — extends the `firmware` partition region to cover the full available flash.
- The **image Makefile** — raises the maximum image size limit so the build system will not reject the larger firmware binary.

### 2.5 — Configure the build

```bash
make menuconfig
```

Select the correct target:

```
Target System  → MediaTek Ralink MIPS
Subtarget      → MT76x8 based boards
Target Profile → GL.iNet GL-MT300N-V2
```

#### Include LuCI (web UI)

```
LuCI → Collections → luci → [*]
```

This automatically pulls in `luci-light`, `uhttpd`, and required dependencies.

#### Include required kernel modules as built-in

> [!IMPORTANT]
> Because this is a custom image with a non-standard flash layout, kernel modules **must** be selected as built-in (`[*]`) rather than as loadable modules (`<M>`). The device cannot install packages from the OpenWrt repository that include kernel modules, because the module ABI must match the running kernel exactly — and the repository modules are built against a standard kernel, not your custom one. User-space packages (those without kernel components) can still be installed normally via `apk`.

Common modules to include as built-in depending on your intended use case:

| Feature | Menu path | Package |
|---|---|---|
| Tailscale VPN | Kernel modules → Network Support | `kmod-tun` |
| WireGuard VPN | Kernel modules → Network Support | `kmod-wireguard` |
| USB Wi-Fi adapters | Kernel modules → USB Support | relevant `kmod-usb-*` |
| Additional filesystems | Kernel modules → Filesystems | relevant `kmod-fs-*` |

In general: use `[*]` for anything you will need at runtime, and keep the image as lean as possible to fit within flash constraints.

### 2.6 — Save and finalize configuration

Exit `menuconfig` saving your changes, then run:

```bash
make defconfig
```

### 2.7 — Build

```bash
make -j$(nproc)
```

A full build on a modern machine takes 30–90 minutes on the first run. Subsequent incremental builds are much faster.

### 2.8 — Locate the output image

The compiled firmware will be in:

```
bin/targets/ramips/mt76x8/
```

The sysupgrade image file will be named:

```
openwrt-ramips-mt76x8-glinet_gl-mt300n-v2-squashfs-sysupgrade.bin
```

This is the firmware binary to be written into the `firmware` partition of the new flash chip.

---

## 3. Assemble the Full Flash Image

With the compiled firmware and the original partition dumps in hand, assemble a complete raw flash image ready for direct programming with `flashrom`.

### Flash partition layout

The partition layout is identical regardless of total flash size — only the `firmware` region grows:

| Partition  | Offset       | Size             |
|------------|--------------|------------------|
| u-boot     | `0x00000000` | 192 KiB          |
| u-boot-env | `0x00030000` | 64 KiB           |
| factory    | `0x00040000` | 64 KiB           |
| firmware   | `0x00050000` | all remaining space |

### 3.1 — Create an empty image

**For 64 MB:**

```sh
dd if=/dev/zero of=fullflash_64mb.bin bs=1M count=64
```

**For 32 MB:**

```sh
dd if=/dev/zero of=fullflash_32mb.bin bs=1M count=32
```

### 3.2 — Write the bootloader and calibration partitions

**For 64 MB:**

```sh
dd if=mtd0-u-boot.bin      of=fullflash_64mb.bin conv=notrunc bs=1 seek=0
dd if=mtd1-u-boot-env.bin  of=fullflash_64mb.bin conv=notrunc bs=1 seek=$((0x30000))
dd if=mtd2-factory.bin     of=fullflash_64mb.bin conv=notrunc bs=1 seek=$((0x40000))
```

**For 32 MB:**

```sh
dd if=mtd0-u-boot.bin      of=fullflash_32mb.bin conv=notrunc bs=1 seek=0
dd if=mtd1-u-boot-env.bin  of=fullflash_32mb.bin conv=notrunc bs=1 seek=$((0x30000))
dd if=mtd2-factory.bin     of=fullflash_32mb.bin conv=notrunc bs=1 seek=$((0x40000))
```

### 3.3 — Write the firmware

**For 64 MB:**

```sh
dd if=openwrt-ramips-mt76x8-glinet_gl-mt300n-v2-squashfs-sysupgrade.bin \
   of=fullflash_64mb.bin conv=notrunc bs=1 seek=$((0x50000))
```

**For 32 MB:**

```sh
dd if=openwrt-ramips-mt76x8-glinet_gl-mt300n-v2-squashfs-sysupgrade.bin \
   of=fullflash_32mb.bin conv=notrunc bs=1 seek=$((0x50000))
```

### 3.4 — Verify the image size

```sh
stat -c%s fullflash_64mb.bin   # expected: 67108864
stat -c%s fullflash_32mb.bin   # expected: 33554432
```

### 3.5 — Record a checksum

Save a checksum before flashing so you can verify the readback later:

```sh
sha256sum fullflash_64mb.bin
# or
sha256sum fullflash_32mb.bin
```

---

## 4. Flash the New IC with flashrom

The physical flash chip is programmed **before** soldering it onto the board, using a CH341A USB programmer and [flashrom](https://github.com/flashrom/flashrom).

### 4.1 — Compatible flash ICs

The following chips were tested and confirmed working as replacements:

| Part number | Size | Package | flashrom support |
|---|---|---|---|
| `MX25L25645GM2I-08G` | 256 Mbit (32 MB) | SOP-8 | Built-in |
| `MX25L51273GZ4I-08G` | 512 Mbit (64 MB) | WSON-8 | Requires patch (see below) |
| `GD25B512MFYIGR` | 512 Mbit (64 MB) | WSON-8 | Built-in |

> **Note:** None of the replacement chips were automatically recognised by the kernel `dmesg` after installation — this is expected since the stock GL.iNet firmware likely has the original chip model hardcoded. The chips function correctly despite this.

### 4.2 — Adding MX25L51273G support to flashrom

The `MX25L51273G` is not present in the flashrom chip database at the time of writing. Add the following entry to `flashchips/macronix.c` in the flashrom source before building. The `MX66L51235F` / `MX25L51245G` entries are structurally similar and were considered, but the record below was tested and confirmed working with `MX25L51273G`:

```c
{
    .vendor         = "Macronix",
    .name           = "MX25L51273G",
    .bustype        = BUS_SPI,
    .manufacture_id = MACRONIX_ID,
    .model_id       = 0x201a,
    .total_size     = 65536,
    .page_size      = 256,
    .feature_bits   = FEATURE_WRSR_WREN | FEATURE_OTP | FEATURE_4BA,
    .tested         = TEST_UNTESTED,
    .probe          = PROBE_SPI_RDID,
    .probe_timing   = TIMING_ZERO,
    .block_erasers  =
    {
        {
            .eraseblocks = { {4 * 1024, 16384} },
            .block_erase = SPI_BLOCK_ERASE_21,
        }, {
            .eraseblocks = { {4 * 1024, 16384} },
            .block_erase = SPI_BLOCK_ERASE_20,
        }, {
            .eraseblocks = { {32 * 1024, 2048} },
            .block_erase = SPI_BLOCK_ERASE_5C,
        }, {
            .eraseblocks = { {32 * 1024, 2048} },
            .block_erase = SPI_BLOCK_ERASE_52,
        }, {
            .eraseblocks = { {64 * 1024, 1024} },
            .block_erase = SPI_BLOCK_ERASE_DC,
        }, {
            .eraseblocks = { {64 * 1024, 1024} },
            .block_erase = SPI_BLOCK_ERASE_D8,
        }, {
            .eraseblocks = { {64 * 1024 * 1024, 1} },
            .block_erase = SPI_BLOCK_ERASE_60,
        }, {
            .eraseblocks = { {64 * 1024 * 1024, 1} },
            .block_erase = SPI_BLOCK_ERASE_C7,
        }
    },
    .write          = SPI_CHIP_WRITE256,
    .read           = SPI_CHIP_READ,
    .voltage        = {2700, 3600},
},
```

### 4.3 — Build flashrom

```bash
meson setup builddir
meson compile -C builddir
meson test -C builddir
meson install -C builddir
```

### 4.4 — Write the image to the chip

Connect the unpopulated flash chip to the CH341A programmer, then write:

```sh
flashrom -p ch341a_spi -w fullflash_64mb.bin
# or for 32 MB:
flashrom -p ch341a_spi -w fullflash_32mb.bin
```

If flashrom reports multiple matching chip IDs, specify the chip explicitly with `-c <chip-name>`.

### 4.5 — Verify the written image

```sh
flashrom -p ch341a_spi -v fullflash_64mb.bin
# or:
flashrom -p ch341a_spi -v fullflash_32mb.bin
```

Compare the checksum of the readback against the one recorded in [Step 3.5](#35--record-a-checksum) to confirm a clean write.

---

## 5. Replace the Flash IC on the PCB

Once the new chip is programmed and verified, proceed with the physical swap.

> [!WARNING]
> SMD rework on the GL-MT300N-V2 requires precision tools and experience with fine-pitch soldering. An SOP-8 package is relatively forgiving; a WSON-8 (no-lead) package requires either a hot-air station or a soldering reflow setup. In the worst case — if no pads or surrounding components are damaged — you can reflow the original chip back onto the board.

Remove the original flash chip and install the newly programmed replacement. Take care not to overheat adjacent components or lift PCB pads.

**Original chip removed:**

![Original flash IC removed from the PCB](media/flash_removed_rs.jpg)

**New chip installed:**

![New flash IC soldered onto the PCB](media/new_flash_installed_rs.jpg)

After reassembly, power on the router. If the swap was successful, it will boot into OpenWrt. Note that **Wi-Fi is disabled by default** in a fresh OpenWrt build — make your first connection via the LAN port.

Once logged in, verify that the expanded storage is visible:

![OpenWrt showing expanded flash storage](media/screenshot.PNG)

---

## Upgrading Firmware in the Future

After this modification, **you do not need to repeat the hardware flash process for future OpenWrt updates**. Instead, rebuild the firmware from source with the same patch applied (adjusting for any new OpenWrt version changes to the patch context), then perform a standard sysupgrade:

```sh
sysupgrade -v openwrt-ramips-mt76x8-glinet_gl-mt300n-v2-squashfs-sysupgrade.bin
```

The compiled sysupgrade image must still use the patched image size limit — do not use official pre-built images from the OpenWrt download server as they target the stock 16 MB layout.
