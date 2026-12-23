---
title: "12 - BGP Fundamentals and Looking Glass"
category: "routing"
tags:
  - networking
  - bgp
  - asn
  - looking-glass
---

# 12 - BGP Fundamentals and Looking Glass

**Border Gateway Protocol (BGP-4, RFC 4271)** exchanges reachability between **Autonomous Systems (ASNs)** over TCP port `179`. Unlike OSPF or IS-IS, BGP is a **policy-driven path-vector protocol**, not a shortest-latency link-state protocol.

## BGP Best-Path Selection Mnemonic (Top 6 Tie-Breakers)

When a router receives multiple valid paths (next-hop reachable, no AS-PATH loop) for the same exact prefix:

1. **Highest Weight** (Cisco-local to single router, not advertised)
2. **Highest `LOCAL_PREF`** (AS-wide outbound traffic preference; default `100`)
3. **Locally Originated** (`network` / `aggregate-address` over learned)
4. **Shortest `AS_PATH`** (fewer autonomous system hops)
5. **Lowest Origin Code** (`IGP (i)` < `EGP (e)` < `Incomplete (?)`)
6. **Lowest `MED` (Metric)** (inbound hint compared across paths from the same neighboring AS by default)
7. **eBGP over iBGP**

## Reading Hurricane Electric (`route-server.he.net`, `AS6939`) Output

Sample `show ip bgp 1.1.1.0/24` columns:
```text
   Network          Next Hop            Metric LocPrf Weight Path
*> 1.1.1.0/24       216.218.252.164          0    100      0 13335 i
*                   198.32.176.31            0     90      0 13335 i
```
- `*` = valid route (next-hop is resolvable).
- `>` = **best path** installed into the RIB/FIB.
- **Right-most ASN in `Path`** (`13335`) = **Origin AS** announcing the prefix; left-most ASN = immediate upstream/peer neighbor.
- Always check **RPKI ROA validity** (`Valid`, `Unknown`, `Invalid`) when investigating suspected BGP hijacks or route leaks.

Next: [13 - DNS, Ping, and Traceroute Interpretation](../diagnostics/13-dns-ping-and-traceroute.md)
