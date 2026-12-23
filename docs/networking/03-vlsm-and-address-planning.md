---
title: "03 - VLSM and Address Planning"
category: "networking"
tags:
  - networking
  - vlsm
  - cidr
  - design
---

# 03 - VLSM and Address Planning

**Variable-Length Subnet Masking (VLSM)** subdivides a parent block (such as `10.20.0.0/24`) into different prefix lengths tailored to each VLAN's host count instead of wasting a full `/24` on a 2-router link.

## The Golden Rule of VLSM: Sort Largest to Smallest

Every CIDR block of size `2^h` **must start on an address divisible by `2^h`**.

- If you allocate a `/30` (`10.20.0.0..3`) *first*, the next free IP is `10.20.0.4`.
- A `/25` (`128` addresses) **cannot** start at `.4` - its next legal boundary is `.128`, creating a 124-address fragmentation hole (`.4..127`).
- By sorting demands **largest host count first**, every block naturally lands on an aligned power-of-two boundary with zero wasted holes!

## Sample Campus Allocation (`10.20.0.0/24`)

Suppose a site requires:
1. **Engineering**: `110` hosts -> needs `/25` (`126` usable)
2. **Voice VLAN**: `50` hosts -> needs `/26` (`62` usable)
3. **Management**: `12` hosts -> needs `/28` (`14` usable)
4. **Core Uplink**: `2` router interfaces -> needs `/31` (`2` usable under RFC 3021)

| Order | Segment | Needed | Prefix | Range | Broadcast | Free Next Cursor |
| ---: | :--- | ---: | :--- | :--- | :--- | :--- |
| 1 | Engineering | `110` | `10.20.0.0/25` | `.1 - .126` | `.127` | `10.20.0.128` |
| 2 | Voice VLAN | `50` | `10.20.0.128/26` | `.129 - .190` | `.191` | `10.20.0.192` |
| 3 | Management | `12` | `10.20.0.192/28` | `.193 - .206` | `.207` | `10.20.0.208` |
| 4 | Core Uplink | `2` | `10.20.0.208/31` | `.208 - .209` | `.209` | `10.20.0.210` (46 IPs spare) |

Try this exact plan live in the **Subnet & VLSM Lab** or via CLI:
```sh
net_hub vlsm 10.20.0.0/24 "Voice-VLAN:50,Engineering:110,Management:12,Core-Uplink:2"
```

Next: [04 - Switching, VLANs, ARP, and MTU](04-osi-tcpip-and-switching.md)
