---
title: "14 - Packet Capture (tcpdump & Wireshark) Triage"
category: "diagnostics"
tags:
  - networking
  - wireshark
  - tcpdump
  - pcap
---

# 14 - Packet Capture (`tcpdump` & Wireshark) Triage

Packets on the wire settle arguments between network, firewall, and application teams in minutes.

## Safe `tcpdump` Capture Habits

Always pass `-nn` (disable reverse DNS and port-name resolution so captures never stall or leak DNS queries) and bound capture size with `-c`:
```sh
# Inspect TCP SYN / SYN-ACK / RST handshake packets on port 443
sudo tcpdump -i any -nn -c 50 'tcp port 443 and (tcp[tcpflags] & (tcp-syn|tcp-rst) != 0)'

# Write full packets (-s 0) to a file for Wireshark analysis
sudo tcpdump -i en0 -nn -s 0 -c 500 -w triage.pcap 'host 192.0.2.10'
```

## High-Signal Wireshark Display Filters

| Symptom | Wireshark Display Filter | Meaning |
| :--- | :--- | :--- |
| Connection refused immediately | `tcp.flags.reset == 1` | Immediate `RST,ACK` after `SYN` usually means host is reachable and port has no listener (or inline firewall sends TCP reset). |
| Connection times out silently | `tcp.flags.syn == 1 && tcp.flags.ack == 0` | Repeated `SYN` retransmissions with zero `SYN-ACK` indicate silent firewall drop, blackhole route, or asymmetric return path. |
| Slow throughput / stalls | `tcp.analysis.retransmission || tcp.analysis.zero_window` | `retransmission` = network loss; `zero_window` = receiving application buffer is full (server/app bottleneck, NOT network loss!). |
| TLS handshake inspection | `tls.handshake.type == 1` | Inspect `ClientHello` SNI, ALPN, and TLS version without decrypting payload. |
| DNS error responses | `dns.flags.response == 1 && dns.flags.rcode != 0` | Spots `NXDOMAIN` (`3`), `SERVFAIL` (`2`), or `REFUSED` (`5`). |

Next: [15 - CompTIA Security+ (SY0-701) Study Blueprint & Port Matrix](../security/15-security-plus-sy0-701-blueprint.md)
