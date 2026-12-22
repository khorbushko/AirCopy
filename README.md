# airCopy

Send files directly between devices on the same Wi-Fi or LAN. No server, no
account, no cloud — files go straight from disk to disk.

Currently works between **macOS and Windows**. Android and iOS come next.

## Features

- **Automatic discovery** over mDNS (`_aircopy._tcp`), with a
  "Connect by address" fallback for networks that block discovery
- **Pairing confirmation** — both screens show the same 6-digit code; the
  receiver accepts and the sender confirms the codes match before anything
  is sent
- **Encrypted transfer** over HTTPS, verified on arrival with SHA-256
- **No overwrites** — existing files are never replaced
- **Drag and drop** or pick files from disk
- **Settings**: English / Ukrainian, light / dark / system theme, device
  name, save folder

## How a transfer works

1. Open airCopy on both devices on the same Wi-Fi or LAN.
2. Pick the files, then choose a nearby device (or connect by address).
3. Both screens show the same 6-digit code. The receiver taps Accept, the
   sender confirms **Codes match** — then the files stream over HTTPS and
   are checked with SHA-256 on arrival.

The protocol is described in
`packages/app_specific/ac_transfer/lib/src/protocol.dart`.

## Getting the Windows build

Windows releases are built by GitHub Actions
(`.github/workflows/build.yml`). From the repo's **Actions** tab, open the
latest successful run and download the **`airCopy-windows`** artifact. It is
a zip of the `Release` folder — keep the whole folder together
(`aircopy.exe`, its `*.dll` files and the `data/` folder) and launch
`aircopy.exe` from it.

Windows 10 build 18362 or later is required. On first launch, allow
airCopy in the firewall for **private networks**, or the PC cannot receive.

## Getting the macOS build

The same run has an **`airCopy-macos`** artifact. Extract it, then the
`airCopy-macos.zip` inside, and move `aircopy.app` to Applications. It runs on
Apple silicon and Intel.

The app is not notarized, so macOS blocks the first launch. Allow it in
**System Settings → Privacy & Security → Open Anyway**.

## Building from source

Requires Flutter 3.35.6. On Windows also Visual Studio 2022 with the "Desktop
development with C++" workload; this Flutter version fails if a newer Visual
Studio is installed.

```sh
flutter pub get
flutter build macos          # macOS
flutter build windows        # on Windows
make test-all                 # analyze is separate: flutter analyze
```

## Structure

- `lib/features` — screens and cubits (home, discovery, files, transfer,
  settings)
- `packages/common` — generic utilities and widgets
- `packages/app_specific` — `ac_dto` (models and contracts), `ac_discovery`,
  `ac_transfer`, `ac_storage`, `ac_styleguide`, `ac_ui_components`, `ac_utils`

## Privacy

Everything runs locally on your LAN. No accounts, no telemetry, no data
leaves the network.
