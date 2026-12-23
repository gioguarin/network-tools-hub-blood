---
title: "06 - IPv6 Addressing, SLAAC, and Neighbor Discovery"
category: "networking"
tags:
  - ccna
  - ipv6
  - slaac
  - ndp
  - dhcpv6
---

# 06 - IPv6 Addressing, SLAAC, and Neighbor Discovery

IPv6 uses **128-bit** addresses written as **eight 16-bit hexadecimal quartets** (`hextets`, separated by `:`), eliminating NAT scarcity, broadcast storms, and IPv4 header checksums at transit routers.

## 1. Two Mandatory Compression Rules (RFC 5952)

1. **Omit leading zeros** inside each 16-bit quartet (`0db8` -> `db8`, `0000` -> `0`, `0040` -> `40` - never strip *trailing* zeros!).
2. **Replace ONE contiguous run of two or more all-zero quartets with `::`** (if tied, compress the longest/first run; using `::` twice in one address is illegal because bit length becomes ambiguous).

Example:
- Uncompressed: `2001:0db8:0000:0000:0000:0000:0050:0100`
- Canonical compressed: `2001:db8::50:100`

## 2. Prefix Types You Must Recognize Instantly

| IPv6 Prefix | Type | IPv4 Conceptual Equivalent & Routing Scope |
| :--- | :--- | :--- |
| `2000::/3` (`2xxx:` or `3xxx:`) | **Global Unicast (GUA)** | Public routable IPv4; standard LAN subnet prefix is **`/64`** |
| `fc00::/7` (deployed as `fd00::/8`) | **Unique Local (ULA)** | RFC 1918 private addresses; routable inside enterprise, not global internet |
| `fe80::/10` (`fe80::/64`) | **Link-Local (LLA)** | Mandatory on every IPv6 interface; used as IGP/OSPFv3/RA **next-hop**, never routed off-link |
| `ff00::/8` | **Multicast** | Replaces **all** IPv4 broadcast (`ff02::1` = all nodes, `ff02::2` = all routers, `ff02::5` = OSPFv3) |
| `::1/128` | **Loopback** | Equivalent to `127.0.0.1` |
| `::/0` | **Default Route** | Equivalent to `0.0.0.0/0` |
| `2001:db8::/32` | **Documentation** | Reserved for guides, exams, and architecture diagrams (RFC 3849) |

> **Anycast**: Not a separate prefix block - it is a regular Unicast address assigned to multiple nodes so routing delivers packets to the topologically nearest instance.

## 3. Neighbor Discovery Protocol (`NDP`, ICMPv6) Replaces ARP

IPv6 has **no ARP** and **no Layer 3 broadcast**:

| ICMPv6 Message | Type | Purpose |
| :--- | ---: | :--- |
| **Router Solicitation (`RS`)** | `133` | Sent by newly booted host to `ff02::2` asking routers for prefix & flags |
| **Router Advertisement (`RA`)** | `134` | Sent by routers to `ff02::1` advertising `/64` prefix, default gateway LLA, MTU, and `A/O/M` flags |
| **Neighbor Solicitation (`NS`)** | `135` | Replaces ARP Request & performs **Duplicate Address Detection (`DAD`)** via **Solicited-Node Multicast** (`ff02::1:ffXX:XXXX`, matching last 24 bits of target IPv6!) |
| **Neighbor Advertisement (`NA`)** | `136` | Replaces ARP Reply with target MAC address |

## 4. SLAAC vs. Stateless DHCPv6 vs. Stateful DHCPv6

Controlled by flags inside the router's **RA (`ICMPv6 Type 134`)**:

| Mode | RA Flags (`A`, `O`, `M`) | Where Host Gets `/64` IP & Default Gateway | Where Host Gets DNS / Domain Options |
| :--- | :--- | :--- | :--- |
| **Pure SLAAC (with RDNSS)** | `A=1, O=0, M=0` | Self-generated from RA `/64` + EUI-64 or RFC 7217 random IID; Gateway = Router's `fe80::` LLA | RA `RDNSS` option (RFC 8106) |
| **Stateless DHCPv6** | `A=1, O=1, M=0` | SLAAC from RA (`fe80::` gateway) | DHCPv6 server (`UDP 546/547`) supplies DNS only (no IP lease state) |
| **Stateful DHCPv6** | `A=0, M=1` | IPv6 address leased by DHCPv6 server; **Default Gateway still comes from RA!** | DHCPv6 server |

Next: [07 - NAT, DHCP, NTP, Syslog, and SNMP Operations](07-nat-dhcp-ntp-and-ip-services.md)
