# Homebrew tap for RRG/Iceman Proxmark

[Homebrew](https://brew.sh) packages for the
[RRG/Iceman Proxmark3](https://github.com/RfidResearchGroup/proxmark3) project on
macOS. Choose one client and install firmware for each device separately.

## Packages

| Formula | Contents |
| --- | --- |
| `proxmark-client` | Command-line client, CDC flasher, scripts, dictionaries and host tools |
| `proxmark-client-gui` | The same client with Qt waveform analysis and image windows |
| `proxmark-firmware-generic` | `PM3GENERIC`, for generic 512 KB devices |
| `proxmark-firmware-rdv4` | `PM3RDV4` |
| `proxmark-firmware-pm5` | `PM5` with Battery Wireless Mod (BWM) support |
| `proxmark-firmware-ultimate` | `PM3ULTIMATE` |
| `proxmark-firmware-custom` | Firmware with selectable platform, extras, feature trimming and standalone mode |

Both clients provide the `proxmark3` and `pm3` commands. Only one client can be
linked at a time. Different firmware packages can coexist. You can install a
client without firmware or the Arm compiler.

## Install

If you have the old combined `proxmark3` package, [unlink it first](#migrating-an-existing-combined-package).
For a fresh install, choose a client and the firmware for your device.
This example installs the CLI client and RDV4 firmware. The full formula
names select this tap even if another tap provides the same names.

```sh
brew tap rfidresearchgroup/proxmark3
brew install rfidresearchgroup/proxmark3/proxmark-client \
  rfidresearchgroup/proxmark3/proxmark-firmware-rdv4
```

For Qt windows, replace `proxmark-client` with `proxmark-client-gui`.
To switch clients, unlink the installed client first. If the other client
is already installed, use `brew link` instead of `brew install`.

```sh
brew unlink rfidresearchgroup/proxmark3/proxmark-client
brew install rfidresearchgroup/proxmark3/proxmark-client-gui
```

Keep the client and firmware on the same release or matching `--HEAD` revisions.
For Proxmark5, use [matching `--HEAD` builds](#proxmark5-install-commands).
The pinned `v4.23346` release lacks the PM5 FPGA and BWM module images.

### Migrating an existing combined package

The old `proxmark3` formula is disabled. `brew upgrade` skips it.
Before installing either new client, unlink the old package to keep its
files in the Cellar. Skip this step if you already switched to a new client.

```sh
brew update
brew unlink --formula proxmark3
```

Choose `proxmark-client-gui` to keep the Qt windows from the old default
installation. Install the firmware that matches your previous configuration.
Homebrew does not transfer the old options automatically.

| Previous firmware configuration | New firmware package |
| --- | --- |
| RDV4 with default firmware options | [`proxmark-firmware-rdv4`](#install) |
| Generic with no other firmware overrides | `proxmark-firmware-generic` |
| `--HEAD --with-pm5` | [`proxmark-firmware-pm5` with a matching `--HEAD` client](#proxmark5-install-commands) |
| Extras, feature trimming, standalone or size overrides | [`proxmark-firmware-custom`](#custom-firmware) with your firmware options |

For custom PM5 builds, replace `--with-pm5` with `--with-5`. Both PM5 builds
enable BWM by default. Use the new package names for future upgrades.

### Proxmark5 install commands

Choose **one** of the following commands for a new PM5 installation or
after unlinking the old combined package.

**CLI**

```sh
brew install --HEAD rfidresearchgroup/proxmark3/proxmark-client \
  rfidresearchgroup/proxmark3/proxmark-firmware-pm5
```

**GUI**

```sh
brew install --HEAD rfidresearchgroup/proxmark3/proxmark-client-gui \
  rfidresearchgroup/proxmark3/proxmark-firmware-pm5
```

## Firmware and flashing

Each firmware package provides `pm3-flash-<name>-all`,
`pm3-flash-<name>-bootrom` and `pm3-flash-<name>-fullimage`, where `<name>` is
`generic`, `rdv4`, `pm5`, `ultimate` or `custom`. For example, to flash both
images from the RDV4 package, run

```sh
pm3-flash-rdv4-all
```

The launchers use the linked client's `pm3-flash-*` commands and the images
under `share/proxmark3/firmware/<name>` in the firmware package. They do not
check which device is connected. Choose firmware that matches your hardware.

## Custom firmware

Use `brew info` to see all options. This example builds Generic firmware with
external flash support.

```sh
brew info rfidresearchgroup/proxmark3/proxmark-firmware-custom
brew install --build-from-source rfidresearchgroup/proxmark3/proxmark-firmware-custom \
  --with-generic --with-flash
```

RDV4 is the default. Choose at most one of `--with-generic`, `--with-5` and
`--with-ultimate`.

- `--with-blueshark` and `--with-smartcard` are incompatible with PM5.
- `--with-5` enables BWM by default. Use `--without-bwm` for a PM5 without
  the addon. Disabling the low-battery beep also disables automatic shutdown.
- `--with-small` requires `--with-generic` and checks the 256 KB size limit.
  You may need to disable features with options such as `--without-lf` or
  `--without-hf` to fit.
- Select one standalone mode with an option such as `--with-hf-mfcsim`, or
  disable standalone mode with `--without-standalone`.

See upstream [Advanced compilation parameters](https://github.com/RfidResearchGroup/proxmark3/blob/master/doc/md/Use_of_Proxmark/4_Advanced-compilation-parameters.md).

## Arm toolchain

Firmware builds use `rfidresearchgroup/proxmark3/arm-none-eabi-gcc`.
On Intel Macs the compiler formula pulls in `zstd` for the compiler and
`xz` for the debugger. Intel builds are untested and may require building
dependencies from source.

If you already have `arm-none-eabi-gcc` from another tap, Homebrew may
refuse to install this tap's compiler. To switch toolchains, run

```sh
brew uninstall arm-none-eabi-gcc
brew install rfidresearchgroup/proxmark3/arm-none-eabi-gcc
```

## For maintainers

CI checks the tap on macOS 15 and 26 (Apple Silicon). Pull requests also
build and test changed formulae. When a firmware build needs the Arm
compiler and no bottle is available for the runner, CI builds the compiler
first.

### Releases

`autobump.yml` opens one PR for the seven packages listed in
`synced_versions_formulae.json`. The Arm compiler is updated separately.
For bot-created PRs, you may need to approve the build workflow in GitHub.

To publish bottles, run `publish.yml` on the default branch while the version
or revision PR is open. Enter its number and optionally the reviewed head SHA.
The latest build for that commit must pass on both macOS runners in the same
attempt. If you reran only the failed jobs, choose **Re-run all jobs** first.

The workflow checks the bottles, uploads them to a draft release and records
their provenance. Each attempt uses a unique release tag. The workflow publishes
the assets, then pushes the formula updates and version tag together. The first
publication uses the upstream tag (for example, `v4.23346`). Later revisions use
`v4.23346-tap.1`, `v4.23346-tap.2` and so on.

The **promote** job marks the release **Latest** after verifying the branch
and tags. If only this job fails, choose **Re-run failed jobs** to retry it
with the original release.
