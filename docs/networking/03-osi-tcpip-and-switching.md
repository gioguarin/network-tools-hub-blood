---
title: "03 - Switching, VLANs, ARP, and MTU"
category: "networking"
tags:
  - networking
  - switching
  - vlan
  - arp
  - mtu
---

# 03 - Switching, VLANs, ARP, and MTU

Most day-to-day enterprise outages look like "the network is down" at first glance, yet stem from four concrete Layer 2 / Layer 3 boundary mechanics.

## 1. MAC Learning & Unknown-Unicast Flooding

An Ethernet switch learns **source MAC addresses** on ingress frames (`MAC -> Port, VLAN`).
- Known destination MAC -> forwarded out the single learned port.
- Broadcast (`ff:ff:ff:ff:ff:ff`) or **unknown unicast** -> flooded out all ports in the same VLAN except the ingress port.

## 2. Access Ports vs. 802.1Q Trunks

- **Access port**: Carries untagged frames for a single VLAN (endpoints, printers, servers without OS VLAN tagging).
- **802.1Q Trunk port**: Inserts a 4-byte VLAN tag (`TPID 0x8100` + 12-bit VLAN ID `1..4094`) so multiple VLANs cross one switch-to-switch or switch-to-router/hypervisor link.
- **Native VLAN rule**: Keep the native VLAN unused and identical on both ends of a trunk, or tag all VLANs to prevent VLAN-hopping ambiguity.

## 3. ARP & Same-Subnet Decision Rule

Before sending an IPv4 packet to destination `D`, a host computes:
```text
(my_ip & my_mask) == (D & my_mask)
```
- **True (same subnet)**: Host ARPs directly for `D`'s MAC address.
- **False (remote subnet)**: Host ARPs for its **Default Gateway's MAC address** and addresses the Ethernet frame to the gateway while keeping `D` as the IPv4 destination IP!
- **Classic misconfiguration**: If a host's mask is wrong (e.g. `/16` instead of `/24`), it may ARP directly for a remote host instead of sending packets to its gateway.

## 4. MTU, Don't Fragment (DF), and TCP MSS Clamping

Standard Ethernet payload **MTU** is `1500` bytes (`1460`-byte TCP MSS after 20B IPv4 + 20B TCP headers).
- GRE, IPsec, WireGuard, or PPPoE overlays reduce inner MTU (`1400` - `1492` bytes).
- Symptom of **PMTUD blackhole** (ICMP Type 3 Code 4 *"Fragmentation Needed"* blocked by a firewall): **`ping` and SSH login prompts succeed, while `https://` page loads or `scp` transfers hang right after TLS ClientHello/ServerHello!**
- Fix: Permit ICMP Type 3 Code 4 (and ICMPv6 Packet Too Big) end-to-end, and clamp TCP MSS on tunnel interfaces (`ip tcp adjust-mss 1360`).

Next: [04 - Routing and Longest-Prefix Match](../routing/04-routing-and-longest-prefix-match.md)
