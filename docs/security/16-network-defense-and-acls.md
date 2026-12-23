---
title: "16 - Network Defense, ACLs, and Change Hygiene"
category: "security"
tags:
  - networking
  - security
  - acl
  - firewall
---

# 16 - Network Defense, ACLs, and Change Hygiene

## 1. Stateless Router ACLs vs. Stateful Firewalls

- **Stateless ACL (Router / Switch TCAM)**: Evaluates every packet independently at line rate with no connection table. If you filter inbound traffic on a stateless interface, you **must explicitly permit ephemeral return traffic** (`established` TCP or return UDP ports) and required ICMP (`Time Exceeded`, `Fragmentation Needed`).
- **Stateful Firewall**: Tracks connection tuples (`src_ip, src_port, dst_ip, dst_port, proto, state`) and automatically allows matching return packets while dropping unsolicited inbound segments.

## 2. Wildcard Masks vs. Subnet Masks

Router ACLs and OSPF `network` statements often use **wildcard masks** (`255.255.255.255 - subnet_mask`):
- `0` bit = **must match**
- `1` bit = **ignore (wildcard)**
- Example: `/26` (`255.255.255.192`) -> wildcard mask `0.0.0.63`.

## 3. Baseline Perimeter & Control-Plane Controls

1. **uRPF / Anti-Spoofing (BCP 38)**: Reject packets arriving from customer/access interfaces with source IPs outside their assigned prefixes, and filter bogon/RFC 1918 source IPs on internet transit edges.
2. **Control-Plane Protection (`CoPP`)**: Restrict SSH/NETCONF/SNMP/BGP management access to dedicated loopback addresses with explicit source-prefix allowlists and rate limits.
3. **Production Change Discipline**:
   - Record **pre-change baseline** (`show ip bgp summary`, interface error counters, route counts, active sessions) before touching config.
   - Define an explicit **rollback trigger and command** (`commit confirmed 5` on JunOS or timed reload/archive rollback) so an accidental management lockout self-recovers.

Next: [17 - Cryptography, PKI, Certificates, and TLS 1.3](17-cryptography-pki-and-tls.md)
