---
title: "08 - Wireless 802.11, WLC Architecture, and Network Automation"
category: "networking"
tags:
  - ccna
  - security-plus
  - wireless
  - wpa3
  - capwap
  - automation
  - restconf
---

# 08 - Wireless 802.11, WLC Architecture, and Network Automation

## 1. RF Bands, Non-Overlapping Channels & AP Architectures

- **2.4 GHz**: Longer range / wall penetration, crowded spectrum; only **three non-overlapping 20 MHz channels in North America: `1`, `6`, and `11`**.
- **5 GHz & 6 GHz (Wi-Fi 6E / 7)**: Many non-overlapping channels (`UNII-1/2/2e/3`), supports `40/80/160 MHz` channel bonding (`DFS` channels avoid weather/military radar).
- **Autonomous AP**: Self-contained config on each AP; switch uplink is an **802.1Q trunk** mapping SSIDs directly to local VLANs.
- **Lightweight AP (`LAP`) + Wireless LAN Controller (`WLC`)**:
  - **Local Mode (Central Switching)**: LAP uplink to access switch is an **Access Port**! All client 802.11 frames tunnel inside **CAPWAP** (`UDP 5246` control DTLS-encrypted, `UDP 5247` data) back to the WLC, whose trunk uplink places traffic onto Dynamic Interface VLANs.
  - **FlexConnect Mode**: Branch AP switches client VLAN traffic locally on an `802.1Q` trunk and survives WAN outage to central WLC.

## 2. Wi-Fi Security (`WPA2` vs. `WPA3`, Personal vs. Enterprise)

| Mode | Authentication | Encryption | Security Posture |
| :--- | :--- | :--- | :--- |
| **WPA2-Personal (PSK)** | Shared Pre-Shared Key (4-way handshake) | `AES-CCMP` | Vulnerable to offline PMKID / 4-way handshake dictionary cracking if passphrase is short |
| **WPA3-Personal (SAE)** | **Simultaneous Authentication of Equals** (Dragonfly DH) | `AES-CCMP` / `GCMP-256` | Blocks offline dictionary attacks + provides forward secrecy per session + mandatory **PMF (`802.11w`)** against deauth floods |
| **WPA2/WPA3-Enterprise** | **`802.1X` + `EAP` + RADIUS** (per-user identity/cert) | Unique dynamic `PMK`/`PTK` per client | Gold standard for enterprise (`EAP-TLS` mutual X.509 certificates is strongest; avoid legacy `LEAP` / unvalidated `PEAP-MSCHAPv2`) |
| **OWE (Enhanced Open)** | Opportunistic Wireless Encryption (unauthenticated DH) | Individualized encryption on guest Wi-Fi | Protects guest cafe/hotel users from passive over-the-air sniffing without a password |

## 3. Network Automation & Programmability (CCNA Domain 6)

### Control Plane vs. Data Plane vs. Management Plane
- **Data Plane (Forwarding Plane)**: Hardware ASICs/TCAM forwarding packets at line rate using FIB, MAC table, and ACLs.
- **Control Plane**: CPU routing/switching protocols (`OSPF`, `BGP`, `STP`, `ARP`) building the tables.
- **Management Plane**: Operator & telemetry interfaces (`SSH`, `SNMPv3`, `Syslog`, `NETCONF`, `RESTCONF`, `gNMI`).
- **SDN Controller (`Northbound` vs. `Southbound` APIs)**:
  - **Northbound API**: Applications/scripts <-> Controller (typically **REST + JSON** over HTTPS).
  - **Southbound API**: Controller <-> Network switches/routers (`OpenFlow`, `NETCONF`, `RESTCONF`, `OpFlex`).

### Configuration Management Tools Comparison

| Tool | Agent on Device? | Transport | Language / Format | Model (Push vs. Pull) |
| :--- | :--- | :--- | :--- | :--- |
| **Ansible** | **Agentless** | `SSH` / `NETCONF` / HTTPS API | **YAML** playbooks | **Push** from control node |
| **Puppet** | Agent (or proxy agent for switches) | HTTPS (`TCP 8140`) | Ruby-like DSL manifests | **Pull** (default) |
| **Chef** | Agent | HTTPS | Ruby DSL (`Recipes`/`Cookbooks`) | **Pull** |
| **Terraform** | Agentless | Provider APIs | HCL (declarative state) | **Push** |

### REST HTTP Verbs & YANG Model Protocols

- `GET` (read, idempotent), `POST` (create / RPC action, non-idempotent), `PUT` (replace whole resource, idempotent), `PATCH` (partial update), `DELETE` (remove, idempotent).
- **`NETCONF`**: Runs over **`SSH` (`TCP 830`)**, encodes YANG data models in **`XML`**.
- **`RESTCONF`**: Runs over **`HTTPS` (`TCP 443`)**, encodes YANG data models in **`JSON`** (`application/yang-data+json`) or **`XML`**.

Next: [09 - L1 Troubleshooting, CDP/LLDP, PoE, QoS, and Campus Design](09-l1-troubleshooting-qos-and-campus-design.md)
