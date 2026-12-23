---
title: "15 - CompTIA Security+ (SY0-701) Study Blueprint & Port Matrix"
category: "security"
tags:
  - security-plus
  - cybersecurity
  - blueprint
  - ports
  - moc
---

# 15 - CompTIA Security+ (SY0-701) Study Blueprint & Port Matrix

This Map of Content organizes every **CompTIA Security+ (SY0-701)** objective across the vault into practical, vendor-neutral defensive engineering notes.

## 1. Official SY0-701 Domain Weights

| Domain | Weight | Vault Study Guides |
| :--- | ---: | :--- |
| 1.0 General Security Concepts | `12%` | CIA Triad, AAA, Non-Repudiation, Control Types & [17 - Cryptography, PKI & TLS](17-cryptography-pki-and-tls.md) |
| 2.0 Threats, Vulnerabilities & Mitigations | `22%` | [19 - Threat Actors, Attacks, MITRE ATT&CK, SIEM & IR](19-threats-mitre-siem-and-incident-response.md), [05 - L2 Spoofing, DHCP Snooping & DAI](../networking/05-stp-etherchannel-and-l2-security.md) |
| 3.0 Security Architecture | `18%` | [16 - Stateless ACLs, Stateful Firewalls & CoPP](16-network-defense-and-acls.md), [18 - IAM, Zero Trust & VPN Architecture](18-iam-zero-trust-and-vpn-architecture.md), [08 - WPA3 & 802.1X Wireless](../networking/08-wireless-80211-wlc-and-automation.md), [20 - Cloud & SASE](20-cloud-sase-governance-and-compliance.md) |
| 4.0 Security Operations | `28%` | [13 - DNS, Ping & Traceroute](../diagnostics/13-dns-ping-and-traceroute.md), [14 - tcpdump & Wireshark Triage](../diagnostics/14-pcap-and-wireshark-triage.md), [19 - SIEM, SOAR & Incident Response](19-threats-mitre-siem-and-incident-response.md) |
| 5.0 Security Program Management & Oversight | `20%` | [20 - Governance, Risk Math (SLE/ALE) & Compliance](20-cloud-sase-governance-and-compliance.md) |

## 2. Security Control Categories vs. Control Functions

Exam questions pair one **Category** (*how* it is implemented) with one **Function** (*when/what* it does):

- **Categories**: **Technical** (firewall ACL, EDR, MFA), **Managerial / Administrative** (acceptable use policy, background checks, change board), **Operational** (security guards, awareness training, tabletop drills), **Physical** (mantrap, bollard, badge lock, Faraday cage).
- **Functions**:
  - **Preventive**: Stops event before occurrence (IPS block rule, MFA, bollard).
  - **Detective**: Discovers event during/after occurrence (IDS alert, SIEM correlation, audit log, CCTV motion alert).
  - **Corrective**: Restores system after incident (immutable backup restore, EDR quarantine, patch deployment).
  - **Deterrent**: Discourages attacker psychologically (warning banner, visible camera/guard).
  - **Compensating**: Temporary alternative control when primary control cannot be applied (network micro-segmentation + WAF virtual patching around a legacy system awaiting maintenance window).
  - **Directive**: Mandates human behavior (security policy, exit signage).

## 3. Insecure Legacy Protocol -> Hardened Replacement Matrix

| Legacy Cleartext Protocol | Port | Secure Replacement | Secure Port |
| :--- | :--- | :--- | :--- |
| FTP | `TCP 20/21` | **SFTP** (SSH) or **FTPS** (TLS) | `TCP 22` / `TCP 989,990` |
| Telnet | `TCP 23` | **SSHv2** | `TCP 22` |
| HTTP | `TCP 80` | **HTTPS (TLS 1.2/1.3)** | `TCP 443` |
| POP3 / IMAP | `TCP 110` / `TCP 143` | **POP3S** / **IMAPS** | `TCP 995` / `TCP 993` |
| SMTP (unencrypted relay) | `TCP 25` | **SMTP Submission + STARTTLS / SMTPS** | `TCP 587` / `TCP 465` |
| DNS (cleartext UDP) | `UDP/TCP 53` | **DoT** (DNS over TLS) / **DoH** (HTTPS) + **DNSSEC** | `TCP 853` / `TCP 443` |
| SNMPv1 / v2c | `UDP 161/162` | **SNMPv3 (`authPriv`)** | `UDP 161/162` |
| LDAP | `TCP/UDP 389` | **LDAPS** | `TCP 636` |
| Syslog (cleartext UDP) | `UDP 514` | **Syslog over TLS** | `TCP 6514` |
| RDP (exposed directly) | `TCP 3389` | **RDP + NLA inside Zero-Trust / VPN bastion** | Tunnelled |

## 4. Quantitative Risk & Availability Formulas

- **Single Loss Expectancy (`SLE`)** = `Asset Value (AV) * Exposure Factor (EF)`
- **Annualized Loss Expectancy (`ALE`)** = `SLE * Annualized Rate of Occurrence (ARO)`
- **RTO (Recovery Time Objective)**: Maximum tolerable *downtime duration* before business impact becomes unacceptable.
- **RPO (Recovery Point Objective)**: Maximum tolerable *data loss window* measured backwards in time (determines backup/replication frequency!).
- **MTBF** (Mean Time Between Failures - reliability) vs. **MTTR** (Mean Time To Repair/Recover).

Next: [16 - Network Defense, ACLs, and Change Hygiene](16-network-defense-and-acls.md)
