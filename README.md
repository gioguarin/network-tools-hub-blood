<p align="left">
  <img src="./assets/app-icon-preview.png" width="96" height="96" alt="Network Tools Hub macOS App Icon" />
</p>

# Network Tools Hub (Blood Edition v0.3.4)

An open-source, capability-isolated **Obsidian-Style Network Administration, CCNA & Security+ Workbench** with a **VS Code-Style Pop-Up Bottom Terminal**, written in [Blood `v0.0.19`](https://github.com/anomalyco/blood/releases/tag/v0.0.19) with a **native Apple Silicon Metal desktop app (`~2.3 MB`)**, a **zero-FFI cross-platform CLI (`~950 KB`)**, **20 pre-baked CCNA (200-301) & CompTIA Security+ (SY0-701) Markdown study guides**, **12 interactive practice drills**, and **100% portable Markdown study bundles** that move cleanly into **Obsidian** or **Notion**.

Replaces a ~200+ MB Electron + `node-pty` prototype with two clean Blood workspace members ([`workspace.blood`](./workspace.blood)):
- [`core/`](./core) (`net_hub`): Zero-FFI, zero-`unsafe` networking, learning, link-integrity, security-guard, fuzzy-search, and `.zip` / folder bundle engine verified by `std.Tape` property shrinking and `pkg/verify` finite-state model checking.
- [`desktop/`](./desktop) (`net_hub_desktop`): Native macOS Metal/AppKit workbench (`pkg/ui` + `ui.doc`) featuring custom GPU vector icons, macOS traffic-light-safe unified chrome, mouse-draggable split panes (`ResizeEW` / `ResizeNS`), 50/50 live Markdown Split editing, and a multi-tab non-blocking bottom terminal drawer.

> [!NOTE]
> Targets **Blood `v0.0.19`** (early pre-alpha). Syntax and compiler cache formats may change across `0.x` releases. Built-in diagnostic tools run as bounded, non-shell OS `argv` vectors with zero network listeners and no `pkg/tls` or `std.crypto` usage.

---

## Key Features for CCNA, Security+ & Network Admin Learners

1. **Obsidian-Style Markdown Study Vault (`Preview` | `Split` | `Edit`)** ([`desktop/markdown_workbench.blood`](./desktop/markdown_workbench.blood), [`docs/`](./docs/INDEX.md))
   - Opens directly into a collapsible dual-root folder Explorer (`PRE-BAKED CURRICULUM` + `MY PERSONAL VAULT`) with instant `pkg/fuzzy` search, structured GFM table & callout & code-card rendering, clickable YAML `#tag` pills (`#ccna`, `#security-plus`, `#ospf`, `#bgp`, `#pki`, `#zero-trust`) that open a **2-Column Related Documents Investigation Grid**, clickable internal `[Markdown Links]` with Back/Forward document history, and one-click **Fork & Edit in Vault**.
   - Multiline `ui.doc.Document` editor supporting **Preview**, **50/50 Live Split**, and **Edit** modes with Undo/Redo (`Cmd+Z` / `Cmd+Shift+Z`), auto-continuing `- ` Markdown bullets, and `+ Subnet Block` snippet insertion.
   - **Mouse-Draggable Side Panel**: Drag the vertical splitter sash between `180pt` and `560pt` (`Cmd+B` to toggle).
2. **VS Code-Style Pop-Up Bottom Terminal Drawer** ([`desktop/terminal_drawer.blood`](./desktop/terminal_drawer.blood))
   - Toggle from the Activity Bar `>_` icon, top-right layout controls, bottom status bar, or `Cmd+J` / `Cmd+T` / `` Cmd+` ``.
   - **Mouse-Draggable Height (`140pt..520pt`)**, multiple tabs (`zsh #1`, `+`), per-tab working directory (`cd`, `pwd`, `clear`), `Up`/`Down` command history, quick network lab starters (`dig`, `ping`, `netstat -rn`, `arp -a`, `ifconfig`), non-blocking `std.sys.IoChild` streaming output, `Kill / Ctrl+C`, and one-click **Save Log to Vault**.
3. **20 Pre-Baked CCNA (200-301 v1.1) & CompTIA Security+ (SY0-701) Guides** ([`docs/INDEX.md`](./docs/INDEX.md))
   - **CCNA 200-301**: Exam Blueprint & Port/Multicast Cheat Sheet, IPv4 Magic-Number & RFC 3021 `/31`, VLSM Design, VLANs/802.1Q/ARP/MTU, Rapid PVST+ & LACP EtherChannel & DHCP Snooping/DAI, IPv6 SLAAC/NDP/DHCPv6, NAT/PAT/DHCP/NTP/Syslog(0-7)/SNMPv3, Single-Area OSPFv2 & HSRP/VRRP/GLBP, Wireless 802.11/WPA3/CAPWAP & RESTCONF/Ansible Automation, and L1 Counters/CDP/LLDP/PoE/QoS/Spine-Leaf.
   - **CompTIA Security+ SY0-701**: Exam Blueprint & Secure Port Matrix, Stateless ACLs & CoPP, AEAD Cryptography/PKI/OCSP Stapling/TLS 1.3, IAM/RADIUS vs. TACACS+/SAML/OIDC/Zero Trust/IPsec/WireGuard, Threat Actors/MITRE ATT&CK/SIEM/SOAR/PICERL Incident Response & Forensics Volatility, and Cloud Shared Responsibility/SASE/Risk Math (`SLE`/`ALE`)/Compliance.
4. **Subnet/VLSM Lab, 12 Practice Drills & Safe BGP/DNS Diagnostics** ([`core/subnet.blood`](./core/subnet.blood), [`core/vlsm.blood`](./core/vlsm.blood), [`core/practice.blood`](./core/practice.blood), [`core/diag.blood`](./core/diag.blood))
   - Visual `NNNN|HHHH` bit-boundary explainer, largest-first VLSM multi-VLAN planner, 12 CCNA + Security+ practice scenarios, and zero-shell `dig`/`ping`/`traceroute` + `AS6939` BGP query guard.
5. **100% Portable Obsidian Folder & Notion `.zip` Bundles** ([`core/bundle.blood`](./core/bundle.blood))
   - Zero vendor lock-in: export an Obsidian-ready vault folder (`INDEX.md` + `curriculum/` + `vault/`) or a Notion-ready `.zip` archive (`Import -> Markdown & CSV`).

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

# Check, lint, and run all 18 verification suites
blood load .
blood check
blood lint core/*.blood desktop/*.blood
blood test
```

### Build & Launch the Native macOS Desktop App (`NetworkToolsHub.app`)

```sh
sh scripts/build-macos-app.sh
open dist/NetworkToolsHub.app
```

*(If updating an existing clone: `git pull && sh scripts/build-macos-app.sh && open dist/NetworkToolsHub.app`)*

---

## CLI Usage (`net_hub`)

```sh
mkdir -p target
blood build net_hub.main -o target/net_hub

./target/net_hub demo
./target/net_hub subnet 192.168.10.130 /26
./target/net_hub vlsm 10.20.0.0/24 "Voice:50,Engineering:110,Management:12,CoreP2P:2"
./target/net_hub drill 10
./target/net_hub drill 10 c
./target/net_hub search "ospf" ./docs ./vault
./target/net_hub bundle-dir ~/Documents/NetworkAdmin-Obsidian-Vault ./docs ./vault
./target/net_hub bundle-zip ~/Documents/NetworkAdmin-Notion-Bundle.zip ./docs ./vault
```

---

## Verification Suite (`18` Suites)

- **Curriculum & Link Integrity**: Automated verification across all 20 built-in CCNA & Security+ Markdown guides ensuring valid YAML frontmatter and zero broken relative `.md` links.
- **Headless Native UI & Layout Geometry (`desktop/desktop_tests.blood`)**: Verifies macOS traffic-light clearance (`brand_group.x >= 80.0pt`), mouse-drag vertical & horizontal split-sash resizing (`side_sash` and `term_sash`), multi-tab terminal drawer, Obsidian 50/50 Split mode + Undo/Redo, and all 6 sections across Dark & Light themes.
- **Property Shrinking & Exhaustive Bounded Model Checking (`pkg/verify`)**: `870` randomized trials across IPv4 subnet laws, adversarial path/BGP fuzzing, and VLSM non-overlap, plus `HubState` BFS model checking + `5/5` `verify.breaks` mutation gates.

---

## License

[MIT](./LICENSE)
