# tevs-driver-xlnx

TechNexion `tevs` V4L2 subdev kernel driver, built as a standalone
out-of-tree Kbuild module for the TechNexion TEVM-AR0822 camera module
(TEVS sensor/ISP + onboard IMU) on an AMD Kria KV260 (K26 SOM, machine
`k26-sm`).

## Upstream

Ported as-is from TechNexion's kernel fork:

- Repo: `git@github.com:TechNexion/linux-tn-imx.git`
- Path: `drivers/media/i2c/tevs/`
- Branch: `tn-imx_6.1.55_2.2.0-next`
- Commit: `bdba5e2e9f5284e7f4dc3c8ee951317afdff3a03`
  (tag-describe `tn-mickledore_6.1.55-2.2.0_20240719-33-gbdba5e2e9f52`)

This driver has no NXP/i.MX-specific dependencies - it's a plain
`i2c_driver` + `v4l2_subdev` - so it ports cleanly as a standalone
module outside of a full `linux-tn-imx` kernel tree.

## Local changes on top of upstream

1. **`tevs_tbls.h`**: added a `"TEVM-AR0822"` sensor-name table entry.
   TEVM = TEVS + onboard IMU (same AR0822 sensor/ISP, extra IMU at I2C
   `0x6a`); the module reports itself as `"TEVM-AR0822"`, which this
   driver snapshot's table didn't have.
2. **`tevs_main.c`**: fixed the enumerated/default mbus code from
   `MEDIA_BUS_FMT_UYVY8_2X8` to `MEDIA_BUS_FMT_UYVY8_1X16` to match
   this platform's `mipi_csi2_rx_subsystem` sink pad (required for
   `v4l2_subdev_link_validate_default()` to pass), and added
   `dev_info()` logging around `tevs_set_stream()`'s standby calls.
3. **`tevs_main.c`**: fixed a repeat-open "Stream Line Buffer Full!"
   hang on the CSI-2 RX — every camera open after the first in a boot
   used to fail. `xilinx-csi2rxss` and the xvip graph both call
   `s_stream` on this subdev, so `tevs_set_stream()` woke the ISP
   before writing its preview configuration on each start, and ran
   twice per actual stream transition. Now it programs the preview
   path while still in standby, wakes the ISP last, and ignores a
   repeated call that doesn't change streaming state. Verified on
   hardware: 12+ consecutive open/capture/close cycles across
   multiple boots with no recurrence.

See individual commit messages for full technical justification.

## Building

As a Yocto/PetaLinux external kernel module (the normal path for this
project): consumed by the `tevs` recipe at
`project-spec/meta-user/recipes-modules/tevs/tevs.bb` in
the `petalinux_kv260_technexion` repo,
which fetches this repo via `SRC_URI`/`SRCREV` and builds it via
`inherit module`. Installed into the image via `IMAGE_INSTALL:append`
in that project's `petalinuxbsp.conf` (package name `kernel-module-tevs`).

For a manual, ad-hoc build against a prebuilt kernel tree:

```sh
make KERNEL_SRC=/path/to/linux-k26_sm-standard-build
```

This produces `tevs.ko`, built from `tevs_main.c` (which includes the
`tevs_tbls.h` sensor table).

## License

GPL-2.0-only (see `COPYING`), matching the upstream kernel tree this
driver was ported from.
