---
title: "Start Here - Network Tools Hub & Portable Study Workflow"
category: "getting-started"
tags:
  - networking
  - ccna
  - security-plus
  - obsidian
  - notion
---

# Start Here - Network Tools Hub & Portable Study Workflow

Welcome to **Network Tools Hub (Blood Edition)**, an open-source macOS workbench modeled on **Obsidian's Markdown vault workflow** combined with **VS Code's resizable panels and pop-up bottom terminal**, pre-loaded with **20 CCNA (200-301) and CompTIA Security+ (SY0-701)** field guides.

## 1. Workbench Layout & Quick Controls

- **Left Activity Bar (Icons)**:
  - **Knowledge Vault (Obsidian Mode)**: Browse the expandable `docs/` curriculum and `vault/` personal notebook tree, fuzzy-search notes, follow clickable internal `[Markdown Links](INDEX.md)`, and edit/create notes in **Preview**, **Split**, or **Edit** mode.
  - **Network Tools**: Switch between the **Subnet & VLSM Lab**, **Interactive Practice Drills**, and **Safe Diagnostics & BGP Looking Glass**.
  - **Resizable Side Panel**: Drag the vertical splitter handle between the side panel and main editor to resize (`180px..560px`), or toggle visibility from the top bar.
  - **Pop-Up Bottom Terminal (VS Code Style)**: Click the Terminal icon in the Activity Bar or top-right layout controls to pop up the docked bottom terminal, drag its top splitter edge to resize height, switch terminal tabs, and run real network/shell commands (`dig`, `ping`, `traceroute`, `ipconfig`, `netstat`, `arp`, `openssl`, `net_hub`).

## 2. Pre-Baked CCNA & CompTIA Security+ Study Tracks

- **Studying for Cisco CCNA (200-301 v1.1)?** Open [CCNA 200-301 Study Blueprint & Cheat Sheet](ccna/00-ccna-200-301-exam-blueprint.md).
- **Studying for CompTIA Security+ (SY0-701)?** Open [CompTIA Security+ (SY0-701) Study Blueprint & Port Matrix](security/00-security-plus-sy0-701-blueprint.md).
- **Browsing all 20 guides?** Open [Full Study Vault Index (MOC)](INDEX.md).

## 3. Zero Lock-In: Move Your Vault to Obsidian or Notion

Every built-in guide in `docs/` and every lab output or personal note saved into `vault/` is plain UTF-8 Markdown with YAML frontmatter and relative links:

1. **Obsidian**: Click **Export Obsidian Vault** (or run `net_hub bundle-dir ~/Documents/NetworkAdmin-Obsidian-Vault ./docs ./vault`), then choose **Open folder as vault** in Obsidian and open `INDEX.md` in Graph View.
2. **Notion**: Click **Export Notion .zip** (or run `net_hub bundle-zip ~/Documents/NetworkAdmin-Notion-Bundle.zip ./docs ./vault`), then choose **Import -> Markdown & CSV** in Notion.
