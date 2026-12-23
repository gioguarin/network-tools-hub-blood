---
title: "09 - L1 Troubleshooting, CDP/LLDP, PoE, QoS, and Campus Design"
category: "networking"
tags:
  - ccna
  - troubleshooting
  - qos
  - poe
  - lldp
  - spine-leaf
---

# 09 - L1 Troubleshooting, CDP/LLDP, PoE, QoS, and Campus Design

## 1. Reading `show interfaces` Error Counters

| Counter / Status | Root Cause | Fix |
| :--- | :--- | :--- |
| `administratively down / down` | `shutdown` configured on interface | `no shutdown` |
| `down / down` | No L1 carrier: unplugged cable, bad SFP, wrong fiber TX/RX pair, speed mismatch | Check transceiver/patch cord, `show interfaces transceiver`, verify remote end is `no shut` |
| `up / down` | L1 electrical/optical carrier present, L2 keepalive/encapsulation failing | Check trunk/channel mismatch or WAN keepalive |
| **Runts** (`< 64 bytes` + bad FCS) | Half-duplex collisions | Set **`speed auto` + `duplex auto`** on both ends |
| **Giants** (`> 1518/1522 bytes`) | Jumbo frames sent into a standard `1500`-MTU port | Align system/interface MTU across link |
| **CRC / FCS Input Errors** | EMI noise, damaged copper/dirty fiber connector, or **duplex mismatch** | Clean fiber / replace cable; eliminate hardcoded half/full mismatch |
| **Late Collisions** (after byte 64) | **Duplex mismatch** (full-duplex end transmits anytime; half-duplex end detects late collision and increments `late collisions` while full-duplex end logs `FCS/CRC`!) or cable > `100m` | Match `auto/auto` (or explicit `full/full`) on both neighbors |

## 2. Neighbor Discovery (`CDP` vs. `LLDP`) & Power over Ethernet (`PoE`)

- **CDP (Cisco Discovery Protocol)**: Cisco proprietary L2 multicast (`01:00:0c:cc:cc:cc`, default `60s` timer / `180s` holdtime); enabled globally by default on IOS (`no cdp run` / `no cdp enable` on untrusted WAN/edge ports!).
- **LLDP (`IEEE 802.1AB`)**: Vendor-neutral standard (`lldp run`, `lldp transmit`, `lldp receive`); **LLDP-MED** negotiates **Voice VLAN** and exact wattage with VoIP phones (`switchport voice vlan 20` tags voice `802.1Q` + `802.1p CoS 5` while keeping PC data untagged on the access VLAN).
- **PoE Standards**:
  - `802.3af` (**PoE**): `15.4 W` max at PSE port (`12.95 W` PD) - basic VoIP phones.
  - `802.3at` (**PoE+**): `30 W` max at PSE - dual-band Wi-Fi APs, PTZ cameras.
  - `802.3bt` (**UPoE / PoE++** Type 3 & Type 4): `60 W` / `90-100 W` - Wi-Fi 6E/7 multi-radio APs, video displays.

## 3. Quality of Service (`QoS`) Essentials (CCNA Domain 4)

- **Classification & Marking Trust Boundary**: Trust or remark `CoS` / `DSCP` at the **access switch / IP phone ingress boundary** (do not blindly trust untrusted PC DSCP markings!).
  - **Layer 2 `CoS` (`802.1p`)**: 3-bit `PRI` field (`0..7`) inside the **802.1Q trunk tag** (only exists on tagged frames; Voice = `CoS 5`).
  - **Layer 3 `DSCP`**: 6-bit field (`0..63`) in the IPv4 `ToS` / IPv6 `Traffic Class` byte (**survives router hops end-to-end!**).
    - **`EF` (Expedited Forwarding, `DSCP 46` / `101110`)**: Voice RTP payload (`< 150 ms` one-way latency, `< 30 ms` jitter, `< 1%` loss) -> serviced by **LLQ (`Low Latency Queuing` strict priority queue)** with a hard bandwidth cap to prevent starving other queues.
    - **`AFxy` (Assured Forwarding)**: `x` = class (`1..4`, higher = better queue), `y` = drop probability (`1` low, `2` medium, `3` high; **higher `y` drops FIRST**, so `AF31` is better than `AF33`!).
- **Policing vs. Shaping**:
  - **Policing**: Enforces rate limit by **immediately dropping (or remarking)** excess bursts (sawtooth TCP retries; applied ingress/egress).
  - **Shaping**: **Buffers and smooths** bursts in memory to match a sub-rate ISP CIR (**egress only**, adds queuing delay instead of immediate drops).

## 4. Three-Tier Campus vs. Two-Tier Spine-Leaf Topologies

- **Three-Tier Campus (`Access -> Distribution -> Core`)**: Scales large enterprise buildings; L2/L3 boundary typically sits at Distribution (SVIs + FHRP) or Routed Access.
- **Two-Tier Collapsed Core (`Access -> Collapsed Core/Distribution`)**: Cost-effective medium campus design.
- **Data Center Spine-Leaf (Clos Fabric)**:
  - Every **Leaf** switch connects to **every Spine** switch via **routed L3 ECMP links** (zero STP blocked links!).
  - **Spines NEVER connect directly to other Spines**, and **Leaves NEVER connect directly to other Leaves** (except dedicated MLAG peer links).
  - Predictable **constant 2-hop East-West latency** (`Leaf A -> any Spine -> Leaf B`) for VM/microservice/storage traffic.

Next: [10 - Routing and Longest-Prefix Match (LPM)](../routing/10-routing-and-longest-prefix-match.md)
