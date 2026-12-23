# Network Tools Hub (Blood Edition)

A native, capability-isolated core and CLI for **Network Tools Hub**, written in [Blood `v0.0.19`](https://github.com/anomalyco/blood/releases/tag/v0.0.19) with zero `unsafe`, zero FFI dependencies, and zero network listeners.

Replaces a ~200+ MB Electron + `node-pty` desktop prototype with a **`~797 KB`** standalone native binary (`arm64` / `x86-64`) backed by randomized property shrinking (`std.Tape`) and exhaustive finite-state model checking (`pkg/verify`).

> [!NOTE]
> Targets **Blood `v0.0.19`** (early pre-alpha). Syntax and compiler cache formats may change across `0.x` releases. This package intentionally exposes zero network listeners and does not depend on `pkg/tls` or `std.crypto`.

---

## What Is Included

| Module | Capabilities (`needs`) | Scope |
| :--- | :--- | :--- |
| [`subnet.blood`](./subnet.blood) | *None* (pure) | IPv4 CIDR & dotted-mask parser, RFC 3021 `/31` (`2` usable hosts) and `/32` (`1` usable host) support, `u64` `/0` host counts without 32-bit overflow, `127.0.0.0/8` loopback classification, CIDR membership checker, and 35-char aligned decimal/binary columns. |
| [`guard.blood`](./guard.blood) | *None* (pure) | External URL scheme allowlist (`http://` and `https://` only), RFC-1123/IPv4/IPv6 host validation, `route-server.he.net` (`AS6939`) route-server allowlist, read-only BGP query sanitizer blocking CRLF (`\r`/`\n`) smuggling and leading `-` flag injection, `1..=20` ping count clamping, and bounded output ring tails. |
| [`vault.blood`](./vault.blood) | `std.sys.Fs` (I/O adapters only) | Explicit read-only `docs/` vs. writable `vault/` roots (`VaultRoots`), path-traversal/drive-letter/null-byte/`.md` containment, bounded `O(segments)` relative Markdown link resolution, and safe GFM HTML/ANSI rendering via first-party `pkg/md` (`unsafe_html: false`). |
| [`hub_state.blood`](./hub_state.blood) | *None* (pure) | Deterministic workspace state machine covering Back/Forward navigation without forward-history truncation, primary session ownership retention, read-only specialist acknowledgments, zero-turn panel overlays, PTY session restart lifecycle, and clean child-session teardown on quit. |
| [`main.blood`](./main.blood) | `std.sys.Stdio`, `std.sys.Env`, `std.sys.Fs` | Native CLI entrypoint (`demo`, `subnet`, `check`, `guard-url`, `guard-bgp`, `md`, `md-save`). |
| [`net_hub_tests.blood`](./net_hub_tests.blood) | `std.sys.MemFs` (in-memory only) | Fixed fixtures, `650` randomized `std.Tape` property trials (`verify.property`), exhaustive BFS model checking (`verify.Model`) + production `HubState` SUT conformance (`verify.Spec.conform`), and `5/5` `verify.breaks` mutation gates. |

---

## Quick Start

Requires [Blood `v0.0.19`](https://github.com/anomalyco/blood/releases/tag/v0.0.19) and Clang 16+ (Xcode Command Line Tools on macOS 15+ Apple Silicon, or Clang 16+ with glibc 2.27+ on Linux `x86-64` / `arm64`).

```sh
git clone https://github.com/gioguarin/network-tools-hub-blood.git
cd network-tools-hub-blood

# Fetch locked first-party packages (pkg/md, pkg/ansi, pkg/verify)
blood pkg fetch

# Typecheck, lint, and run all 11 verification suites
blood load .
blood check
blood lint *.blood
blood test

# Build and run native release executable
mkdir -p target
blood build net_hub.main -o target/net_hub
./target/net_hub demo
```

---

## CLI Usage

```sh
# RFC 3021 /31 point-to-point calculation with aligned binary octets
./target/net_hub subnet 10.20.30.41 255.255.255.254

# Check whether an IPv4 address belongs to a target CIDR block
./target/net_hub check 192.168.1.45 192.168.1.0/24

# Validate an external URL against the http(s) allowlist
./target/net_hub guard-url "https://route-server.he.net/lg"

# Validate a read-only BGP route-server query
./target/net_hub guard-bgp route-server.he.net "show ip bgp 1.1.1.0/24"

# Render a contained Markdown document from docs/ to terminal ANSI
./target/net_hub md docs/START_HERE.md ./docs ./vault
```

### Add as a Blood Dependency

```sh
blood pkg add github:gioguarin/network-tools-hub-blood@v0.1.0
```

---

## Verification & Measured M5 Max Benchmarks

Measured locally on an Apple M5 Max (`macOS 26.6.2`, `Apple clang 21.0.0`, `blood 0.0.19`):

| Step | Wall Time | Notes |
| :--- | :--- | :--- |
| Cold `blood load .` | `0.61s` | Initial workspace + dependency store build |
| Incremental `blood check` | `0.31s` | Single-file edit recheck |
| Warm `blood check` | `0.01s` | No-change store verification (`10 ms`) |
| `blood lint *.blood` | `0.08s` | `0` lint findings |
| `blood test` | `1.39s` - `3.06s` | 11 suites: fixtures, `650` `std.Tape` fuzz trials, BFS model check + SUT conformance, `5` mutation gates |
| `blood build net_hub.main` | `1.74s` | `797 KB` Mach-O 64-bit `arm64` binary (`libSystem.B.dylib` only) |

---

## License

[MIT](./LICENSE)
