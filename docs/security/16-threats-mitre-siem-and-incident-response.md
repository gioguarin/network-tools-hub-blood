---
title: "16 - Threat Actors, MITRE ATT&CK, SIEM, and Incident Response"
category: "security"
tags:
  - security-plus
  - soc
  - mitre-attack
  - siem
  - incident-response
  - forensics
---

# 16 - Threat Actors, MITRE ATT&CK, SIEM, and Incident Response

## 1. Threat Actors, Social Engineering & Email Authentication

- **Actor Profiles**: **Nation-State / APT** (well-funded, stealthy, geopolitical/espionage), **Organized Cybercrime** (financially motivated ransomware/extortion), **Hacktivist** (ideological defacement/DDoS/leaks), **Insider Threat** (malicious or unintentional employee/contractor with valid credentials), **Shadow IT** (unsanctioned SaaS/hardware bypassing security controls).
- **Email Anti-Spoofing Trio (Must Know All Three)**:
  1. **`SPF` (`TXT` record)**: Lists authorized sending mail-server IPs for a domain.
  2. **`DKIM` (`TXT` public key)**: Cryptographically signs email headers/body with sender's private key to prove domain authenticity & transit integrity.
  3. **`DMARC` (`_dmarc.` `TXT` record)**: Enforces alignment policy (`p=none`, `p=quarantine`, `p=reject`) when SPF/DKIM fail and sends aggregate/forensic reports.

## 2. High-Frequency Network, Credential & Application Attacks

| Attack | Mechanism | Primary Mitigation |
| :--- | :--- | :--- |
| **VLAN Hopping (Double Tagging / Switch Spoofing)** | Exploits DTP auto-trunking or native VLAN untagged frame stripping | `switchport mode access`, `switchport nonegotiate`, unused Native VLAN |
| **ARP Cache Poisoning** | Unsolicited gratuitous ARP replies bind attacker MAC to gateway IP | **Dynamic ARP Inspection (`DAI`)** + DHCP Snooping |
| **DNS Amplification / Reflection** | Small spoofed UDP queries produce huge DNS `ANY`/DNSSEC responses | BCP 38 source anti-spoofing, disable open recursion, DNS Response Rate Limiting (`RRL`) |
| **Password Spraying** | Tries 1-2 common passwords across *thousands* of accounts to evade per-user lockout | Phishing-resistant **MFA (`FIDO2/WebAuthn`)**, breached-password blocklists |
| **Credential Stuffing** | Replays leaked `email:password` pairs from third-party breaches | Unique passwords + MFA + bot rate limiting |
| **Pass-the-Hash / Kerberoasting** | Uses stolen NTLM hashes or cracks offline Kerberos `TGS` service-account tickets | Disable NTLMv1/v2 where possible, `gMSA` / 25+ char service account passwords, Credential Guard |
| **SQL Injection (`SQLi`)** | Unsanitized input alters database AST (`' OR 1=1 --`) | **Parameterized queries / Prepared statements** (WAF is defense-in-depth, not root fix!) |
| **Cross-Site Scripting (`XSS`)** | Unescaped output executes attacker JS in victim browser | Context-aware output encoding + strict `Content-Security-Policy` (`CSP`) |
| **SSRF (Server-Side Request Forgery)** | Tricks backend server into fetching internal URLs (`169.254.169.254` cloud IMDS) | Strict egress allowlists, block private/link-local ranges, **IMDSv2** session tokens |
| **TOCTOU (Race Condition)** | State changes between permission check and resource use | Atomic OS operations (`openat`, file descriptors, database transactions/locks) |

## 3. Threat Frameworks & Vulnerability Scoring

- **Cyber Kill Chain** (Lockheed Martin, 7 linear phases): *Reconnaissance -> Weaponization -> Delivery -> Exploitation -> Installation -> Command & Control (`C2`) -> Actions on Objectives*.
- **MITRE ATT&CK**: Granular matrix of real-world **Tactics** (*why*, e.g. Initial Access, Persistence, Privilege Escalation, Lateral Movement, Exfiltration) and **Techniques / Sub-techniques** (*how*, e.g. `T1059` Command Interpreter).
- **Diamond Model**: Maps every intrusion across 4 vertices: **Adversary**, **Capability**, **Infrastructure**, and **Victim**.
- **Vulnerability Triage**:
  - **`CVE`** (Common Vulnerabilities and Exposures ID) + **`CVSS`** (`0.0..10.0` severity base/temporal/environmental score) + **`CISA KEV`** (Known Exploited Vulnerabilities actively exploited in the wild - patch KEVs ahead of theoretical high-CVSS findings!).
  - **Credentialed vs. Non-Credentialed Scans**: Credentialed scans log in via SSH/WMI to read exact installed package versions with far fewer false negatives.

## 4. SOC Telemetry (`SIEM`, `SOAR`, `EDR`) & Incident Response Lifecycle

- **SIEM**: Aggregates & normalizes logs (`Syslog`, `NetFlow/IPFIX`, DNS, CloudTrail, IdP, EDR) for time-synchronized correlation rules and threat hunting.
- **SOAR**: Executes automated playbooks/runbooks (enrich IOCs, open ticket, isolate host, block IP) with human approval gates for high-impact actions.

### Incident Response Lifecycle (SANS `PICERL` / NIST SP 800-61)
1. **Preparation**: Policies, playbooks, asset inventory, immutable offline backups, NTP sync, jump hosts, contact lists.
2. **Identification / Detection & Analysis**: Validate alert vs. false positive, scope affected hosts/accounts, assign severity, start **Chain of Custody**.
3. **Containment**: Short-term (EDR network isolation, VLAN quarantine, revoke sessions - **do not power off before capturing volatile RAM if forensics is required!**) and long-term containment.
4. **Eradication**: Remove root cause (patch vulnerability, delete persistence/webshells, rotate compromised keys/KRBTGT).
5. **Recovery**: Restore from verified clean backups, monitor closely in production for re-infection.
6. **Lessons Learned (Post-Incident Review)**: Blameless post-mortem within 1-2 weeks updating detections, playbooks, and preventive controls.

### Digital Forensics Order of Volatility (RFC 3227 - Most Volatile First!)
1. **CPU Registers & L1/L2/L3 Cache**
2. **System RAM**, Kernel Routing/ARP Tables, Active Network Connections, Running Processes
3. **Temporary Filesystems / Swap / Pagefile**
4. **Persistent Local Disk (`NVMe` / `SSD` / `HDD`)** (bit-stream image + SHA-256 hash verification + write blocker)
5. **Remote / SIEM Logs & Monitoring Telemetry**
6. **Archival / Offline Backups**

Next: [17 - Cloud Security, SASE, Governance, and Compliance](17-cloud-sase-governance-and-compliance.md)
