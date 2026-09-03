# MacDrift: Wi-Fi MAC Address Changer for macOS Tahoe

MacDrift is a free, open-source Wi-Fi MAC address changer for macOS Tahoe. Randomize or set a custom MAC address from Terminal or a locally built app.

[한국어](README.ko.md)

<p align="center">
  <img src="assets/macdrift-icon.png" width="160" height="160" alt="MacDrift icon">
</p>

## Features

- Disconnects from the current Wi-Fi network without turning Wi-Fi off.
- Applies a random unicast MAC address or a MAC address you specify.
- Shows the current MAC address.
- Restores macOS Private Wi-Fi Address behavior by restarting the Mac.

## Installation

### Method 1: Prebuilt release (recommended)

Installing the command-line tool does not require Xcode or Apple Command Line Tools. At the end, the installer asks whether to build the optional one-click app locally; choosing it requires Apple Command Line Tools.

```bash
curl -fsSL https://raw.githubusercontent.com/clusine/macdrift/main/install.sh | zsh
```

At the end of the installation, enter `y` when prompted to build and install
the one-click app:

```text
Create and install the local one-click app? This requires Apple Command Line Tools. [y/N] y
```

The app is built locally and installed at `~/Applications/MacDrift.app`.

### Method 2: Build from source

This method requires Apple Command Line Tools.

```bash
xcode-select --install
```

Build and install from source with one command:

```bash
curl -fsSL https://raw.githubusercontent.com/clusine/macdrift/main/install.sh | zsh -s -- source
```

Manual alternative:

```bash
git clone https://github.com/clusine/macdrift.git
cd macdrift
sudo make install
```

## Usage

### Help

Run MacDrift without an option, or use `--help`:

```bash
macdrift
macdrift --help
```

```text
Usage: macdrift [OPTION] [DEVICE]

Options:
  -r, --random       Apply a random MAC address.
  -m, --mac MAC      Apply a specific MAC address.
  -l, --local        Use a locally administered address with --random.
  -s, --show         Show the current MAC address.
  -c, --check        Check requirements without changing the network.
      --restore      Restart to restore Private Wi-Fi Address behavior.
  -v, --version      Show the version.
  -h, --help         Show this help message.

DEVICE defaults to en0 when omitted.
```

### Check

Check the interface and helper without changing the network:

```bash
macdrift --check
```

```text
Interface: en0
CoreWLAN helper: ready (en0)
Ready: no network settings were changed.
```

### Apply a random MAC address

```bash
macdrift --random
```

MacDrift disconnects from the current AP without turning Wi-Fi off, applies a random unicast MAC address, and displays the actual address before and after the change. The first byte is also randomized.

```text
Disconnecting from the current Wi-Fi AP...
✓ Disconnected from en0.

Interface: en0

MAC address changed
Before:  aa:bb:cc:dd:ee:ff
After:   e4:11:22:33:44:55

✅ Done

📶 Reconnect to Wi-Fi from the macOS Wi-Fi menu.
```

Reconnect to the Wi-Fi network manually after the command finishes.

To use the recommended locally administered form, add `--local`:

```bash
macdrift --random --local
```

### Apply a specific MAC address

Use a unicast MAC address in six-pair hexadecimal format. It does not have to start with `02`; a locally administered unicast prefix such as `02`, `06`, `0A`, or `0E` is recommended to avoid conflicts with hardware-assigned addresses.

```bash
macdrift --mac 02:11:22:33:44:55
```

The output and reconnection steps are the same as for `--random`, but the `After` value is the address you specified.

### Select a device

Add a device as the last argument to use it instead of the default `en0`:

```bash
macdrift --random en1
macdrift --mac 02:11:22:33:44:55 en1
```

The device argument also works with `--check` and `--show`.

### Show the version

```bash
macdrift --version
```

```text
MacDrift 0.1.0
```

### Show MAC addresses

```bash
macdrift --show
```

This option does not change the network.

```text
Interface: en0
Current:   02:11:22:33:44:55
```

### Restore Private Wi-Fi Address

```bash
macdrift --restore
```

```text
The Mac must restart to restore Private Wi-Fi Address behavior.
Restart now? [y/N]
```

Enter `y` to restart the Mac and clear the manually applied MAC address. Any other answer cancels the restart.

## 💡 Tips & Tricks

### 🖥️ Create a one-click app

The installer asks whether to build and install the one-click app locally:

```text
Optional one-click app:
  MacDrift.app is built locally from source on this Mac.
  No prebuilt app is downloaded, and Developer ID signing or notarization is not used.
  Apple Command Line Tools are required to build it.
Create and install the local one-click app? This requires Apple Command Line Tools. [y/N] y
```

Enter `y` to build it on your Mac and install it at `~/Applications/MacDrift.app`. The installer never downloads a prebuilt app.

You can also create it manually from the cloned repository:

```bash
make app
open ./dist/MacDrift.app
```

The app is created at `./dist/MacDrift.app` with the MacDrift icon, command, and helper bundled inside. Opening it requests administrator permission and applies a random MAC address. You can drag the app to `Applications` or the Dock for quick access.

## ⚠️ Caution

- To use macOS Private Wi-Fi Address options such as `Off`, `Fixed`, or `Rotating` again, you must restart the Mac.
- Restarting clears the manually applied MAC address, so it will no longer remain active.

## Uninstallation

If you cloned the repository:

```bash
cd macdrift
sudo make uninstall
```

Or use the remote uninstaller:

```bash
curl -fsSL https://raw.githubusercontent.com/clusine/macdrift/main/install.sh | zsh -s -- uninstall
```

## License

Released under the [MIT License](LICENSE).
