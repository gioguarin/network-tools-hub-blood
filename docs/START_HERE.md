---
title: "Start Here - Network Tools Hub & Portable Study Workflow"
category: "getting-started"
tags:
  - networking
  - study-guide
  - obsidian
  - notion
---

# Start Here - Network Tools Hub & Portable Study Workflow

Welcome to **Network Tools Hub (Blood Edition)**, an open-source, capability-isolated workbench for learning and practicing network administration, IPv4/VLSM design, routing, DNS/packet diagnostics, and defensive network engineering.

## 1. How This Workbench Is Organized

1. **Subnet & VLSM Lab**: Compute IPv4 network/broadcast/host ranges (including RFC 3021 `/31` point-to-point links and `/32` host routes), inspect the exact Network-vs-Host bit boundary (`NNNN|HHHH`), split blocks equally, or build non-overlapping **VLSM** VLAN plans.
2. **Interactive Practice Drills**: Eight hands-on troubleshooting and design scenarios covering magic-number subnetting, default-gateway VLAN mismatches, VLSM sizing, Longest-Prefix Match (LPM) traps, and BGP path selection.
3. **Safe Diagnostics & Looking Glass**: Run bounded, non-shell `ping`, `traceroute`, and `dig` queries or validate read-only BGP route-server commands for `route-server.he.net` (`AS6939`).
4. **Portable Knowledge Base (`docs/` + `vault/`)**: Read the built-in curriculum (`docs/`) and save your own tool outputs, worked drills, and study notes directly into `vault/` as standard Markdown files.

## 2. Moving Your Study Bundle to Obsidian or Notion

Every document in `docs/` and `vault/` uses plain UTF-8 Markdown, standard YAML frontmatter (`title`, `category`, `tags`), GitHub Flavored Markdown tables, and relative Markdown links:

- **Move to Obsidian**:
  1. Click **Export Obsidian Folder** in the desktop app (or run `net_hub bundle-dir ~/Documents/NetAdmin-Vault ./docs ./vault`).
  2. In Obsidian, choose **Open folder as vault** and pick that folder.
  3. Open `INDEX.md` to view the linked Map of Content in **Graph View**.
- **Move to Notion**:
  1. Click **Export Notion .zip** in the desktop app (or run `net_hub bundle-zip ~/Documents/netadmin-bundle.zip ./docs ./vault`).
  2. In Notion, click **Import -> Markdown & CSV** and upload `netadmin-bundle.zip`.

## 3. Suggested Learning Path

- Start with [Curriculum Index](INDEX.md)
- Master binary boundaries in [01 - IPv4 and Subnetting Fundamentals](networking/01-ipv4-and-subnetting.md)
- Design multi-VLAN networks in [02 - VLSM and Address Planning](networking/02-vlsm-and-address-planning.md)
- Understand L2/L3 switching in [03 - Switching, VLANs, ARP, and MTU](networking/03-osi-tcpip-and-switching.md)
- Learn forwarding decisions in [04 - Routing and Longest-Prefix Match](routing/04-routing-and-longest-prefix-match.md)
- Inspect internet paths in [05 - BGP Fundamentals and Looking Glass](routing/05-bgp-and-looking-glass.md)
