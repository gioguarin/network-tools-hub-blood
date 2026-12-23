---
title: "06 - DNS, Ping, and Traceroute Interpretation"
category: "diagnostics"
tags:
  - networking
  - dns
  - traceroute
  - ping
  - troubleshooting
---

# 06 - DNS, Ping, and Traceroute Interpretation

## 1. How Not to Misread `traceroute`

`traceroute` sends probes with incrementing IP `TTL = 1, 2, 3, ...` and measures the time until each transit router's **control-plane CPU** generates an ICMP `Time Exceeded` reply.

**Golden Rule of Traceroute Analysis**:
- **Case A - Single Middle Hop Shows `* * *` or High Latency, Final Hop Is `0%` Loss & Normal RTT**:
  - **NOT packet loss!** Transit routers de-prioritize or rate-limit control-plane ICMP generation (`CoPP`) while hardware ASICs forward transit traffic at line rate.
- **Case B - Latency or Loss Jumps at Hop `K` AND Persists on Every Subsequent Hop (`K..Destination`)**:
  - Genuine congestion, routing asymmetry, or link degradation starting at or returning from hop `K` (run bidirectional traceroute / MTR from both source and destination ASNs, because return paths are frequently asymmetric!).

## 2. Fast DNS Triage with `dig`

| Command | What It Isolates |
| :--- | :--- |
| `dig +noall +answer +comments example.com A` | Recursive resolver's answer, `status:` (`NOERROR`, `NXDOMAIN`, `SERVFAIL`), and remaining cache TTL |
| `dig @1.1.1.1 example.com A` vs `dig @8.8.8.8 example.com A` | Distinguishes broken local stub/ISP resolver from global DNS failure |
| `dig +trace example.com A` | Walks `.` root -> TLD -> authoritative nameservers to spot delegation or DNSSEC `SERVFAIL` breaks |
| `dig -x 1.1.1.1` | Reverse `PTR` lookup (`in-addr.arpa` / `ip6.arpa`) |

Next: [07 - Packet Capture (`tcpdump` & Wireshark) Triage](07-pcap-and-wireshark-triage.md)
