---
title: "09 - STP, EtherChannel, and Layer 2 Security"
category: "networking"
tags:
  - ccna
  - security-plus
  - stp
  - etherchannel
  - lacp
  - dhcp-snooping
  - dai
---

# 09 - STP, EtherChannel, and Layer 2 Security

Redundant Layer 2 links prevent single-cable outages, yet an unblocked Layer 2 loop causes **broadcast storms**, **MAC table thrashing**, and **duplicate frame delivery** within milliseconds because Ethernet frames have no `TTL` field.

## 1. Spanning Tree Protocol (`802.1D` vs. Rapid PVST+ `802.1w`)

1. **Elect One Root Bridge** (per VLAN in PVST+/Rapid-PVST+):
   - Lowest **Bridge ID** = `[Priority (4 bits, multiples of 4096, default 32768) + Extended System ID (VLAN ID, 12 bits)] : [6-byte MAC]`.
   - Tie-breaker when priorities match (`32768 + VLAN`): **lowest MAC address wins** (often the oldest closet switch unless you explicitly set `spanning-tree vlan 1-4094 root primary` on core switches!).
2. **Elect One Root Port (RP)** on every non-root switch:
   - Lowest cumulative **Root Path Cost** to the Root Bridge (`10G = 2`, `1G = 4`, `100M = 19` in short mode).
   - Tie-breakers in exact order:
     1. Lowest cumulative Root Path Cost
     2. Lowest **upstream sender Bridge ID**
     3. Lowest **upstream sender Port Priority + Port ID** (not local port ID!)
3. **Elect One Designated Port (DP)** per collision/link segment; block remaining ports (`Alternate` / `Discarding` in RSTP).

### RSTP (`802.1w`) vs. Legacy `802.1D` States

| `802.1D` State | RSTP (`802.1w`) State | Learns MACs? | Forwards User Frames? |
| :--- | :--- | :--- | :--- |
| Disabled / Blocking / Listening | **Discarding** | No | No |
| Learning | **Learning** | Yes | No |
| Forwarding | **Forwarding** | Yes | Yes |

### Essential STP Toolkit Guards

- **PortFast** (`spanning-tree portfast`): Immediately transitions access/host ports to `Forwarding` (skipping Listening/Learning) so DHCP does not time out. Never enable on switch-to-switch Uplinks.
- **BPDU Guard** (`spanning-tree bpduguard enable`): Places a PortFast access port into **`err-disabled`** the instant a BPDU arrives, preventing rogue or accidental switches on wall jacks.
- **Root Guard** (`spanning-tree guard root`): Configured on distribution ports facing access/customer switches; puts port into **`root-inconsistent`** if a superior BPDU claims Root Bridge.

## 2. EtherChannel / Link Aggregation (`LACP` vs. `PAgP`)

Bundles up to 8 active physical links into one logical `Port-channel` interface so STP sees a single logical link instead of blocking N-1 redundant uplinks.

| Protocol | Standard | Valid Bundling Combinations | Invalid Combination |
| :--- | :--- | :--- | :--- |
| **LACP** | IEEE `802.3ad` / `802.1AX` | `active + active`, `active + passive` | `passive + passive` (neither initiates!) |
| **PAgP** | Cisco Proprietary | `desirable + desirable`, `desirable + auto` | `auto + auto` |
| **Static** | Manual | `on + on` (no negotiation health check; avoid if LACP available) | `on + active/desirable` (causes loops/drops!) |

> **Member Consistency Check**: Every physical member port in an EtherChannel **must** match speed, duplex, access VLAN (or trunk mode + native VLAN + allowed VLAN list), and STP settings.

## 3. Layer 2 First-Hop Security (CCNA Domain 5 & Security+)

| Control | Threat Mitigated | How It Works |
| :--- | :--- | :--- |
| **Port Security** | CAM/MAC table overflow & unauthorized MACs | Caps learned MACs per access port (`sticky`); violation modes: `protect` (drop silently), `restrict` (drop + syslog/counter), **`shutdown`** (default -> `err-disabled`). |
| **DHCP Snooping** | Rogue DHCP servers & DHCP starvation | Marks uplink ports **`trusted`** and access ports **`untrusted`** (default). Drops `DHCPOFFER` / `DHCPACK` arriving on untrusted ports and builds the **DHCP Snooping Binding Table** (`MAC + IP + VLAN + Port + Lease`). |
| **Dynamic ARP Inspection (DAI)** | Man-in-the-Middle ARP cache poisoning | Validates ARP packets on untrusted ports against the **DHCP Snooping Binding Table** (or static `arp access-list` for static-IP servers); rate-limits ARP PPS. |
| **IP Source Guard** | IPv4 source spoofing on access ports | Uses DHCP Snooping bindings to program hardware ACLs blocking packets with spoofed source IP/MAC. |

Next: [10 - IPv6 Addressing, SLAAC, and Neighbor Discovery](10-ipv6-addressing-slaac-and-ndp.md)
