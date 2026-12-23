---
title: "12 - OSPFv2, FHRP (HSRP/VRRP), and WAN Operations"
category: "routing"
tags:
  - ccna
  - ospf
  - hsrp
  - vrrp
  - routing
---

# 12 - OSPFv2, FHRP (HSRP/VRRP), and WAN Operations

## 1. Single-Area OSPFv2 (`Area 0`, IP Protocol `89`, AD `110`)

OSPF routers flood **Link-State Advertisements (`LSAs`)** inside an area so every router builds an identical **Link-State Database (`LSDB`)** and runs Dijkstra's **Shortest Path First (`SPF`)** algorithm with itself as root.

### Router-ID (`32-bit` dotted decimal) Election Order
1. Explicit `router-id A.B.C.D` under `router ospf <pid>` (always configure explicitly in production!)
2. Highest active **Loopback** IPv4 address at OSPF process startup
3. Highest active **physical `up/up` interface** IPv4 address

> Changing Router-ID after OSPF starts does not take effect until `clear ip ospf process` (briefly drops adjacencies!).

### OSPF Neighbor Adjacency Requirements (All 7 Must Match!)

If two routers stay stuck in `DOWN`, `INIT`, `2-WAY`, or `EXSTART/EXCHANGE`, check this exact checklist:

| Requirement | Failure Symptom if Mismatched |
| :--- | :--- |
| 1. **Area ID** | Packets dropped immediately; zero neighbor state |
| 2. **Hello / Dead Timers** (`10s/40s` Broadcast & P2P) | No neighbor formed |
| 3. **Same Primary IPv4 Subnet & Mask** (except unnumbered P2P) | No neighbor formed |
| 4. **Authentication Type & Secret** | Packets rejected |
| 5. **Unique Router-IDs** | Duplicate Router-ID syslog warning; refuses adjacency |
| 6. **Stub Area Flags** | No neighbor formed |
| 7. **Interface IP MTU** | Neighbors reach **`EXSTART` / `EXCHANGE`** and reset repeatedly during DBD exchange! |

> **Network Type Mismatch Trap**: If Router A is `broadcast` (elects DR/BDR) and Router B is `point-to-point` (no DR/BDR) with matching `10s/40s` timers, `show ip ospf neighbor` actually shows `FULL`, **yet neither installs routes** because LSA topologies disagree! Set `ip ospf network point-to-point` on both ends of `/30` or `/31` router links.

### OSPF Cost & Reference Bandwidth

Default OSPF reference bandwidth is `100 Mbps` (`Cost = RefBW / InterfaceBW`, minimum `1`), which makes `100M`, `1G`, `10G`, and `100G` all cost `1`! Always configure consistent reference bandwidth across **every** router in the domain:
```text
router ospf 1
 auto-cost reference-bandwidth 100000   ! 100G = 1, 10G = 10, 1G = 100
 passive-interface default
 no passive-interface GigabitEthernet0/0
```

## 2. First-Hop Redundancy Protocols (`HSRP`, `VRRP`, `GLBP`)

End hosts usually take a single default-gateway IPv4 address. FHRPs let two or more Layer 3 switches/routers share a **Virtual IP (`VIP`)** and **Virtual MAC (`VMAC`)** for sub-second failover:

| Feature | HSRP (Cisco) | VRRP (IETF RFC 5798) | GLBP (Cisco) |
| :--- | :--- | :--- | :--- |
| Scope | Proprietary (`v1` & `v2`) | Open standard (`IP Proto 112`) | Proprietary |
| Roles | `Active` + `Standby` + Listeners | `Master` + `Backup(s)` | `AVG` (1) + up to 4 active `AVFs` |
| Active Load Balancing | Per-VLAN only (MHSRP) | Per-VLAN only | **Yes** (per-host ARP replies distribute across AVFs) |
| Preemption Default | **Disabled** (enable `standby 10 preempt`!) | **Enabled** by default | Disabled on AVG by default |
| Virtual MAC | v1: `0000.0c07.acXX`<br>v2: `0000.0c9f.fXXX` | `0000.5e00.01XX` | `0007.b400.XXYY` |

> **Design Rule**: Align the **HSRP Active Router** with the **STP Root Bridge** for each VLAN so L2 frames do not trombone across an extra inter-switch trunk before hitting the default gateway.

Next: [13 - Wireless 802.11, WLC Architecture, and Network Automation](../networking/13-wireless-80211-wlc-and-automation.md)
