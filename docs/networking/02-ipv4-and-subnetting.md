---
title: "02 - IPv4 and Subnetting Fundamentals"
category: "networking"
tags:
  - networking
  - ipv4
  - subnetting
  - rfc-3021
---

# 02 - IPv4 and Subnetting Fundamentals

An IPv4 address is an unsigned 32-bit integer written as four 8-bit octets (`0..255`). A CIDR prefix `/N` (`0..32`) marks how many leading bits identify the **Network (`N`)** versus the **Host (`H`)**: `host_bits = 32 - N`.

## The Magic-Number (Block Size) Method

You never need a calculator on an exam or outage bridge if you memorize the powers of two inside one octet (`128, 64, 32, 16, 8, 4, 2, 1`):

1. Find the **interesting octet**: `floor(N / 8) + 1` (for `/24`..`/31`, octet 4).
2. Compute remaining host bits in that octet: `r = 8 - (N % 8)` (when `N % 8 == 0`, the boundary sits cleanly between octets).
3. **Block size (`magic number`)** = `2^r`. Subnet boundaries are exact multiples of `2^r` (`0, block, 2*block, ...`).

### Worked Example: `192.168.10.130/26`

- `/26` = `24 + 2` network bits -> interesting octet is **Octet 4**, with `8 - 2 = 6` host bits.
- Block size = `2^6 = 64`.
- Multiples of `64` in octet 4: `0, 64, 128, 192`.
- `130` lands inside `[128..191]`:
  - **Network Address**: `192.168.10.128`
  - **First Usable Host**: `192.168.10.129`
  - **Last Usable Host**: `192.168.10.190`
  - **Directed Broadcast**: `192.168.10.191` (one below next network `.192`)

## Common Prefix Reference (Including RFC 3021 `/31`)

| CIDR | Dotted Mask | Block Size | Total IPs | Usable Hosts | Primary Use Case |
| :--- | :--- | ---: | ---: | ---: | :--- |
| `/24` | `255.255.255.0` | `256` | `256` | `254` | Standard user/server VLAN |
| `/25` | `255.255.255.128` | `128` | `128` | `126` | Half-split `/24` segment |
| `/26` | `255.255.255.192` | `64` | `64` | `62` | Medium branch / Voice VLAN |
| `/27` | `255.255.255.224` | `32` | `32` | `30` | Small service / management subnet |
| `/28` | `255.255.255.240` | `16` | `16` | `14` | DMZ or appliance cluster |
| `/29` | `255.255.255.248` | `8` | `8` | `6` | HA firewall + router VIP segment |
| `/30` | `255.255.255.252` | `4` | `4` | `2` | Legacy point-to-point WAN link |
| `/31` | `255.255.255.254` | `2` | `2` | `2` | **RFC 3021** modern point-to-point router link |
| `/32` | `255.255.255.255` | `1` | `1` | `1` | Router loopback / host route |

> **Why `/31` has `2` usable hosts**: On a point-to-point link between exactly two routers, there is no shared broadcast medium. RFC 3021 permits both the `...0` and `...1` host bit addresses as router interfaces, doubling point-to-point IPv4 efficiency over `/30`.

Next: [03 - VLSM and Address Planning](03-vlsm-and-address-planning.md)
