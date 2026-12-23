---
title: "10 - Routing and Longest-Prefix Match (LPM)"
category: "routing"
tags:
  - networking
  - routing
  - lpm
  - ospf
---

# 10 - Routing and Longest-Prefix Match (LPM)

Two completely separate decisions build and use a router's forwarding table:
1. **Control Plane (RIB selection)**: When *the exact same prefix* (for example `10.12.45.0/24`) is learned from multiple protocols (Connected, Static, OSPF, eBGP), **Administrative Distance (AD)** picks which protocol installs into the FIB, and **Metric** breaks ties within one protocol (enabling ECMP when equal).
2. **Data Plane (FIB packet forwarding)**: Across *different prefix lengths* already installed in the FIB, **Longest-Prefix Match (LPM) ALWAYS wins**, regardless of Administrative Distance or Metric!

## The #1 Longest-Prefix Match Exam & Production Trap

Before choosing the route with the largest `/N`, **verify the destination IP actually matches those `N` bits!**

Suppose a packet arrives for `10.12.45.200` against this FIB:

| Prefix | Next-Hop | Protocol | Matches `10.12.45.200`? |
| :--- | :--- | :--- | :--- |
| `0.0.0.0/0` | `ISP-Edge` | Static | **Yes** (`0` bits match everything) |
| `10.12.0.0/16` | `Core-1` | OSPF | **Yes** (`10.12.*.*`) |
| `10.12.45.0/24` | `Dist-2` | OSPF | **Yes** (`10.12.45.0..255`) |
| `10.12.45.128/26` | `Firewall-3` | Static | **NO!** (`.128/26` only covers `.128..191`) |

Winner: **`10.12.45.0/24 -> Dist-2`**!

## Administrative Distance Quick Table (Cisco IOS Reference)

| Route Source | Default AD |
| :--- | ---: |
| Directly Connected | `0` |
| Static Route | `1` |
| External BGP (eBGP) | `20` |
| OSPF | `110` |
| IS-IS | `115` |
| Internal BGP (iBGP) | `200` |

Next: [11 - OSPFv2, FHRP (HSRP/VRRP), and WAN Operations](11-ospfv2-fhrp-and-wan-operations.md)
