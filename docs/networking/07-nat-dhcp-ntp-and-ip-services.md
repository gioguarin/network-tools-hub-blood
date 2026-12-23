---
title: "07 - NAT, DHCP, NTP, Syslog, and SNMP Operations"
category: "networking"
tags:
  - ccna
  - nat
  - dhcp
  - ntp
  - syslog
  - snmp
---

# 07 - NAT, DHCP, NTP, Syslog, and SNMP Operations

## 1. IPv4 NAT & PAT Four-Term Coordinate System

Memorize the two axes independently:
- **Inside vs. Outside**: Who owns the host (`Inside` = your enterprise LAN; `Outside` = internet server).
- **Local vs. Global**: Where the packet is observed (`Local` = address seen on your private LAN before NAT; `Global` = public routable address seen on the internet after NAT).

| Term | Standard Outbound Enterprise PAT Meaning | Example |
| :--- | :--- | :--- |
| **Inside Local** | Private RFC 1918 IP of internal host | `192.168.10.25:51422` |
| **Inside Global** | Public WAN IP (+ port) representing internal host on internet | `198.51.100.10:51422` |
| **Outside Local** | Destination IP as seen from inside LAN (usually identical to Outside Global unless Destination NAT is used) | `203.0.113.80:443` |
| **Outside Global** | Real public IP of external server on the internet | `203.0.113.80:443` |

### PAT (` NAT Overload `) IOS Pattern
```text
interface GigabitEthernet0/0
 ip nat inside
interface GigabitEthernet0/1
 ip nat outside
!
access-list 10 permit 192.168.10.0 0.0.0.255
ip nat inside source list 10 interface GigabitEthernet0/1 overload
```

## 2. DHCP DORA & Relay Agent (`ip helper-address`)

1. **Discover** (`Client -> Broadcast 255.255.255.255`, src `0.0.0.0:68` -> dst `:67`)
2. **Offer** (`Server -> Client`)
3. **Request** (`Client -> Broadcast` confirming chosen server offer)
4. **Acknowledge** (`Server -> Client` finalizing lease, mask, router, DNS)

Because routers **do not forward Layer 3 local broadcasts** (`255.255.255.255`), a central DHCP server in another VLAN requires **`ip helper-address <dhcp-server-ip>`** on the **client-facing router interface / SVI**, which relays the client broadcast as a **unicast** UDP packet carrying `GIADDR` (the router's SVI IP) so the DHCP server picks the right scope!

## 3. NTP, Syslog Severity Levels & SNMPv3

### Syslog Severity Levels (`0..7` - Lower Number = More Severe!)

Mnemonic: **E**very **A**wesome **C**isco **E**ngineer **W**ill **N**eed **I**cecream **D**aily

| Level | Keyword | Meaning |
| ---: | :--- | :--- |
| `0` | **Emergencies** | System unusable |
| `1` | **Alerts** | Immediate action needed |
| `2` | **Critical** | Critical hardware/power condition |
| `3` | **Errors** | Interface down / error condition |
| `4` | **Warnings** | Warning threshold crossed |
| `5` | **Notifications** | Normal significant event (`%LINEPROTO-5-UPDOWN`) |
| `6` | **Informational** | Routine informational message |
| `7` | **Debugging** | Verbose `debug` output (`logging trap informational` sends `0..6`) |

### SNMPv2c vs. SNMPv3 Security Levels

- **SNMPv1 / v2c**: Cleartext `community` strings (`ro` / `rw`) sent in UDP `161`/`162` - vulnerable to packet capture and replay.
- **SNMPv3** security modes:
  1. `noAuthNoPriv`: Username check only, no crypto.
  2. `authNoPriv`: HMAC-SHA integrity/authentication, cleartext payload.
  3. **`authPriv` (Best Practice)**: HMAC-SHA authentication **plus AES encryption**.

Next: [08 - Wireless 802.11, WLC Architecture, and Network Automation](08-wireless-80211-wlc-and-automation.md)
