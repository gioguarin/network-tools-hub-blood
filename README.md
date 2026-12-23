# Network Tools Hub (Blood Edition)

An open-source, capability-isolated **Network Administration Learning & Diagnostics Workbench** written in [Blood `v0.0.19`](https://github.com/anomalyco/blood/releases/tag/v0.0.19) with a **native Apple Silicon Metal desktop app (`2.2 MB`)**, a **zero-FFI cross-platform CLI (`~950 KB`)**, an **8-scenario interactive practice drill engine**, and **100% portable Markdown study bundles** that move cleanly into **Obsidian** or **Notion**.

Replaces a ~200+ MB Electron + `node-pty` prototype with two clean Blood workspace members ([`workspace.blood`](./workspace.blood)):
- [`core/`](./core) (`net_hub`): Zero-FFI, zero-`unsafe` networking, learning, security-guard, fuzzy-search, and `.zip` / folder bundle engine verified by `std.Tape` property shrinking and `pkg/verify` finite-state model checking.
- [`desktop/`](./desktop) (`net_hub_desktop`): Native macOS Metal/AppKit 3-pane desktop application (`pkg/ui`) packaged into a self-contained `dist/NetworkToolsHub.app` bundle.

> [!NOTE]
> Targets **Blood `v0.0.19`** (early pre-alpha). Syntax and compiler cache formats may change across `0.x` releases. All network diagnostics run as bounded, non-shell OS `argv` vectors with zero network listeners and no `pkg/tls` or `std.crypto` usage.

---

## Key Features for Learners & Network Administrators

1. **Subnet Calculator, Hand-Calculation Explainer & VLSM Planner** ([`core/subnet.blood`](./core/subnet.blood), [`core/vlsm.blood`](./core/vlsm.blood))
   - IPv4 `/0..=32` and contiguous dotted-mask parser with **RFC 3021 `/31` (`2` usable hosts)** and `/32` (`1` usable host) support.
   - Visual **`NNNN|HHHH` bit-boundary & magic-number explainer** plus 35-char aligned decimal/binary columns so students learn *why* an address lands in a block.
   - Automatic largest-first **VLSM multi-VLAN address planner** verified for zero pairwise overlap and exact power-of-two boundary alignment.
2. **Interactive Practice Drills** ([`core/practice.blood`](./core/practice.blood))
   - Eight realistic troubleshooting and design drills across Subnetting, RFC 3021 transit links, Default-Gateway VLAN mismatches, VLSM sizing, Longest-Prefix Match (LPM) traps, and BGP `LOCAL_PREF` vs. `AS_PATH` tie-breaking, complete with hints and step-by-step derivations.
3. **Safe Non-Shell Diagnostics & BGP Looking-Glass Guard** ([`core/guard.blood`](./core/guard.blood), [`core/diag.blood`](./core/diag.blood))
   - Runs `dig`, `ping`, and `traceroute` directly via `std.sys.run_bytes` (`argv` vector, **zero `sh -c`**, 8-second timeout, 32 KiB capture cap).
   - Validates external URLs (`http://` and `https://` only) and read-only `route-server.he.net` (`AS6939`) BGP queries while blocking CRLF (`\r`/`\n`) command smuggling and leading `-` flag injection.
4. **10-Guide Curriculum & Portable Obsidian / Notion Bundles** ([`docs/`](./docs/INDEX.md), [`core/vault.blood`](./core/vault.blood), [`core/bundle.blood`](./core/bundle.blood))
   - Ships a 10-guide Markdown curriculum (`docs/INDEX.md`) and saves your calculations, drills, diagnostics, and custom study notes into `vault/` with standard YAML frontmatter (`title`, `category`, `tags`) and relative Markdown links.
   - **Move to Obsidian**: Export a ready-to-open folder (`INDEX.md` Map of Content + `curriculum/` + `vault/`) and choose *Open folder as vault* in Obsidian.
   - **Move to Notion**: Export a single `.zip` archive (`pkg/zip`) and choose *Import -> Markdown & CSV* in Notion.
   - **Safe Study-Pack Import**: Imports external `.zip` Markdown packs with decompression limits and atomic zip-slip (`../`), drive-letter, control-byte, and `.md`-only path containment.

---

## Quick Start

Requires [Blood `v0.0.19`](https://github.com/anomalyco/blood/releases/tag/v0.0.19) and Clang 16+ (Xcode Command Line Tools 16.3+ on macOS 15+ Apple Silicon).

```sh
# Ensure Blood is on your PATH (if installed via Blood's official install.sh)
export PATH="$HOME/.blood/bin:$PATH"

git clone https://github.com/gioguarin/network-tools-hub-blood.git
cd network-tools-hub-blood

# Fetch locked first-party packages (ui, md, fuzzy, zip, verify)
blood pkg fetch

# Check, lint, and run all 17 verification suites
blood load .
blood check
blood lint core/*.blood desktop/*.blood
blood test
```

### Launch the Native macOS Desktop App (`NetworkToolsHub.app`)

```sh
# Build self-contained macOS .app bundle (bundles docs/ inside Contents/Resources/docs)
sh scripts/build-macos-app.sh
open dist/NetworkToolsHub.app
```

Or run directly from the checkout during development:

```sh
blood run net_hub_desktop.main
```

---

## CLI Usage (`net_hub`)

Build the standalone cross-platform CLI (`macOS` & `Linux`):

```sh
mkdir -p target
blood build net_hub.main -o target/net_hub

# Full capability showcase
./target/net_hub demo

# Subnet calculation + NNNN|HHHH bit-boundary hand-calculation guide
./target/net_hub subnet 192.168.10.130 /26

# Non-overlapping VLSM multi-VLAN address plan
./target/net_hub vlsm 10.20.0.0/24 "Voice:50,Engineering:110,Management:12,CoreP2P:2"

# Interactive practice drills (list prompt or grade an answer)
./target/net_hub drill 6
./target/net_hub drill 6 c

# Fuzzy-search curriculum & personal vault notes
./target/net_hub search "bgp" ./docs ./vault

# Export portable study bundles for Obsidian (folder) or Notion (.zip)
./target/net_hub bundle-dir ~/Documents/NetworkAdmin-Obsidian-Vault ./docs ./vault
./target/net_hub bundle-zip ~/Documents/NetworkAdmin-Notion-Bundle.zip ./docs ./vault
```

---

## Verification Suite (`17` Suites)

- **Fixed Fixtures**: RFC 3021 `/31`, `/32`, `/0`, VLSM sorting, all 8 practice drills, URI/BGP security guards, `MemFs` read-only `docs/` vs. writable `vault/`, Obsidian folder + Notion `.zip` round-trip, and atomic zip-slip/script rejection.
- **Property Shrinking (`verify.property` / `std.Tape`)**: `870` randomized trials across IPv4 subnet laws (`300`), adversarial path/BGP fuzzing (`350`), and VLSM non-overlap + power-of-two boundary alignment (`220`).
- **Exhaustive Bounded Model Checking (`pkg/verify`)**: Breadth-first state exploration + production `HubState` SUT conformance (`verify.Spec.conform`) + `5/5` `verify.breaks` mutation gates.
- **Headless Native UI Verification**: Renders all 5 desktop views (Dark & Light themes), dispatches interactive controls, and verifies Back/Forward navigation via `ui.FakeShell` and `ui.OutlineText`.

---

## License

[MIT](./LICENSE)
