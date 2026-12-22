# airCopy

Sends files directly between devices on the same Wi-Fi or LAN. No server, no
account. Works between macOS and Windows; Android and iOS come next.

## How a transfer works

1. Devices find each other over mDNS (`_aircopy._tcp`). Where the network
   blocks that, use "Connect by address".
2. Both screens show the same 6-digit code. The receiver accepts and the
   sender confirms that the codes match.
3. Files stream over HTTPS from disk to disk and are checked with SHA-256.

The protocol is described in
`packages/app_specific/ac_transfer/lib/src/protocol.dart`.

## Structure

- `lib/features`: screens and cubits
- `packages/common`: generic utilities and widgets
- `packages/app_specific`: `ac_dto` (models and contracts), `ac_discovery`,
  `ac_transfer`, `ac_storage`, `ac_styleguide`, `ac_ui_components`, `ac_utils`

## Build

```sh
flutter build macos
flutter build windows   # on Windows, with Visual Studio's C++ workload
make test-all
```

Windows needs version 10 build 18362 or later. It asks about the firewall on
first launch: allow private networks, or the PC cannot receive.
