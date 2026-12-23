# Network Tools Hub - Quick Reference

Welcome to the built-in read-only `docs/` bundle for **Network Tools Hub (Blood Edition)**.

## Common RFC 3021 & CIDR Blocks

| Prefix | Subnet Mask | Total Addresses | Usable Hosts | Notes |
| :--- | :--- | :--- | :--- | :--- |
| `/32` | `255.255.255.255` | `1` | `1` | Single host route |
| `/31` | `255.255.255.254` | `2` | `2` | RFC 3021 point-to-point link |
| `/30` | `255.255.255.252` | `4` | `2` | Legacy point-to-point link |
| `/24` | `255.255.255.0` | `256` | `254` | Standard LAN segment |

## Allowlisted Public Route Server Queries

- `route-server.he.net` (`AS6939`)
- Read-only commands:
  - `show ip bgp <ipv4[/0..32]>`
  - `show ipv6 bgp <ipv6[/0..128]>`
  - `show ip bgp summary`
  - `show ipv6 bgp summary`
  - `traceroute <host>`
  - `ping <host>`
