---
title: "CCNA 200-301 Study Blueprint & Exam Cheat Sheet"
category: "ccna"
tags:
  - ccna
  - networking
  - blueprint
  - cheat-sheet
  - moc
---

# CCNA 200-301 Study Blueprint & Exam Cheat Sheet

This Map of Content organizes every **Cisco CCNA (200-301 v1.1)** topic in the vault with high-yield exam tables, CLI verification commands, and direct links to hands-on workbench labs.

## 1. Official Exam Domain Weights

| Domain | Weight | Core Vault Guides |
| :--- | ---: | :--- |
| 1.0 Network Fundamentals | `20%` | [01 - IPv4 and Subnetting](../networking/01-ipv4-and-subnetting.md), [02 - VLSM Planning](../networking/02-vlsm-and-address-planning.md), [10 - IPv6, SLAAC & NDP](../networking/10-ipv6-addressing-slaac-and-ndp.md) |
| 2.0 Network Access | `20%` | [03 - Switching, VLANs, ARP & MTU](../networking/03-osi-tcpip-and-switching.md), [09 - STP, EtherChannel & L2 Security](../networking/09-stp-etherchannel-and-l2-security.md), [13 - Wireless 802.11 & WLC](../networking/13-wireless-80211-wlc-and-automation.md) |
| 3.0 IP Connectivity | `25%` | [04 - Routing & Longest-Prefix Match](../routing/04-routing-and-longest-prefix-match.md), [12 - OSPFv2, FHRP & WAN](../routing/12-ospfv2-fhrp-and-wan-operations.md), [05 - BGP & Looking Glass](../routing/05-bgp-and-looking-glass.md) |
| 4.0 IP Services | `10%` | [11 - NAT, DHCP, NTP, Syslog & SNMP](../networking/11-nat-dhcp-ntp-and-ip-services.md), [06 - DNS, Ping & Traceroute](../diagnostics/06-dns-ping-and-traceroute.md) |
| 5.0 Security Fundamentals | `15%` | [08 - Network Defense & ACLs](../security/08-network-defense-and-acls.md), [09 - DHCP Snooping & DAI](../networking/09-stp-etherchannel-and-l2-security.md), [15 - AAA, RADIUS/TACACS+ & VPNs](../security/15-iam-zero-trust-and-vpn-architecture.md) |
| 6.0 Automation & Programmability | `10%` | [13 - REST APIs, JSON, Ansible & SDN](../networking/13-wireless-80211-wlc-and-automation.md) |

## 2. High-Yield Protocol, Port & Multicast Table

| Protocol / Feature | Transport & Port / Address | Notes |
| :--- | :--- | :--- |
| SSH / SFTP | `TCP 22` | Encrypted CLI & file transfer (replaces Telnet `TCP 23`) |
| TACACS+ | `TCP 49` | Cisco device administration AAA (encrypts full packet) |
| DNS | `UDP 53` (queries) / `TCP 53` (zone xfer, >512B) | Use `dig +noall +answer` in bottom terminal |
| DHCP (IPv4) | `UDP 67` (Server) / `UDP 68` (Client) | Relay via `ip helper-address` on router SVI/subinterface |
| DHCPv6 | `UDP 546` (Client) / `UDP 547` (Server) | Triggered by Router Advertisement `M=1` or `O=1` |
| TFTP | `UDP 69` | Unauthenticated IOS image / config backup transfer |
| NTP | `UDP 123` | Stratum `0` = atomic/GPS clock; `1..15` valid; `16` unsynced |
| SNMP | `UDP 161` (Agent poll) / `UDP 162` (Trap/Inform) | Always prefer **SNMPv3 `authPriv`** in production |
| BGP | `TCP 179` | Inter-AS path-vector routing (`eBGP AD 20`, `iBGP AD 200`) |
| Syslog | `UDP 514` (or `TCP 6514` TLS) | Levels `0` (Emergencies) through `7` (Debugging) |
| RADIUS | `UDP 1812` (Auth) / `UDP 1813` (Acct) | Standard `802.1X` network access AAA |
| CAPWAP | `UDP 5246` (Control) / `UDP 5247` (Data) | Lightweight AP <-> Wireless LAN Controller tunnel |
| OSPF All-SPF / DR | `IP Proto 89`, `224.0.0.5` / `224.0.0.6` (`ff02::5` / `ff02::6`) | Hello `10s` / Dead `40s` on Broadcast & P2P |
| HSRP v1 / v2 | `UDP 1985`, `224.0.0.2` (v1) / `224.0.0.102` (v2) | v1 MAC `0000.0c07.acXX`; v2 MAC `0000.0c9f.fXXX` |
| VRRP | `IP Proto 112`, `224.0.0.18` | Vendor-neutral FHRP; virtual MAC `0000.5e00.01XX` |

## 3. Top IOS Show Commands for Fast Exam Triage

```text
show ip interface brief              ! L1 Status (up/administratively down) + L2 Protocol + IPv4
show interfaces trunk                ! Allowed/active 802.1Q VLANs & Native VLAN per trunk
show spanning-tree vlan 10           ! Root Bridge ID, Root/Designated/Alternate roles & states
show etherchannel summary            ! Flags: (P) bundled, (D) down, (I) stand-alone, (s) suspended
show ip route                        ! RIB codes (C, L, S, O, B, D) + [AD/Metric] + next-hop
show ip ospf neighbor                ! Neighbor RID, Priority, State (FULL/DR, FULL/BDR, 2WAY/DROTHER)
show ip nat translations             ! Inside Local, Inside Global, Outside Local, Outside Global
show access-lists                    ! ACE sequence numbers and live packet match counters
```

Return to: [Curriculum Index](../INDEX.md)
