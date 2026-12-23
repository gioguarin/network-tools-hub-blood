---
title: "18 - IAM, AAA, Zero Trust, and VPN Architecture"
category: "security"
tags:
  - security-plus
  - ccna
  - iam
  - zero-trust
  - radius
  - tacacs
  - ipsec
  - wireguard
---

# 18 - IAM, AAA, Zero Trust, and VPN Architecture

## 1. AAA Protocols: RADIUS vs. TACACS+

| Attribute | RADIUS | TACACS+ |
| :--- | :--- | :--- |
| **Primary Use Case** | **Network Access** (`802.1X` Wi-Fi/wired NAC, VPN user login) | **Device Administration** (Router/Switch/Firewall CLI privilege & per-command authorization) |
| **Transport & Ports** | `UDP 1812` (Auth) / `UDP 1813` (Accounting) (or RadSec `TCP 2083`) | `TCP 49` |
| **Payload Encryption** | Encrypts **password attribute only** in Access-Request (unless EAP/TLS) | Encrypts **entire AAA packet body** |
| **AAA Separation** | Combines Authentication + Authorization in one `Access-Accept` | Cleanly separates **AuthN**, **AuthZ** (every typed CLI command!), and **Accounting** |

## 2. Federation & Modern Identity Protocols

- **SAML 2.0**: **XML**-based enterprise **SSO** assertions between an Identity Provider (`IdP`) and Service Provider (`SP`), primarily browser workflows.
- **OAuth 2.0**: **Authorization delegation** framework (issues scoped `access_token`s via Authorization Code + **PKCE**; not an authentication protocol by itself!).
- **OpenID Connect (`OIDC`)**: Thin identity **authentication** layer built on top of OAuth 2.0 using signed **JSON Web Tokens (`JWT` `id_token`)**.
- **Kerberos (`UDP/TCP 88`)**: Ticket-based mutual authentication inside Active Directory realms (`AS -> TGT`, `TGS -> Service Ticket`); requires tight **NTP clock synchronization** (<5 minutes skew) to prevent replay.

### Access Control Models
- **DAC (Discretionary)**: Resource *owner* sets permissions (standard UNIX `chmod` / NTFS ACLs).
- **MAC (Mandatory)**: OS enforces security labels (`Top Secret`, `Confidential`) & compartments (`SELinux`, military classifications); owners cannot downgrade labels.
- **RBAC (Role-Based)**: Permissions tied to job roles (`NOC-ReadOnly`, `NetEng-Admin`).
- **ABAC (Attribute-Based)**: Dynamic policy evaluating multiple context attributes (`user.role == "SRE" && device.posture == "healthy" && time in change_window`).

## 3. Zero Trust Architecture (NIST SP 800-207)

Replaces "trusted internal LAN vs. untrusted WAN" perimeter assumptions with *never trust implicitly, verify continuously per request*:
- **Control Plane**:
  - **Policy Engine (`PE`)**: Evaluates identity, MFA strength, endpoint EDR posture, geo/time, and threat intel against policy.
  - **Policy Administrator (`PA`)**: Issues ephemeral session tokens/credentials and signals the enforcement point.
- **Data Plane**:
  - **Policy Enforcement Point (`PEP`)**: Inline gateway, mTLS proxy, ZTNA broker, or micro-segmentation switch/agent that terminates, inspects, and permits/terminates the specific session.

## 4. VPN Architecture (`IPsec` vs. `WireGuard` vs. `TLS`)

### IPsec Suite (`IKEv2` + `ESP`)
- **Phase 1 (`IKE SA`, `UDP 500` / `UDP 4500` NAT-T)**: Mutual authentication (X.509 certs or PSK) + Diffie-Hellman key exchange establishing a secure management channel.
- **Phase 2 (`Child / IPsec SA`)**: Negotiates unidirectional data-plane tunnels:
  - **`AH` (Authentication Header, `IP Proto 51`)**: Integrity + authentication over outer IP header (breaks through NAT; **no encryption**!).
  - **`ESP` (Encapsulating Security Payload, `IP Proto 50`)**: **Confidentiality (`AES-GCM`) + Integrity + Anti-Replay** (NAT-T friendly).
  - **Transport Mode** (encrypts IP payload only, host-to-host / GRE-over-IPsec) vs. **Tunnel Mode** (encapsulates entire original IP packet inside a new outer IP header, site-to-site gateway VPN).
- **WireGuard**: Modern lean kernel UDP VPN using fixed opinionated primitives (`Noise_IK`, `Curve25519`, `ChaCha20-Poly1305`, `BLAKE2s`) and Cryptokey Routing (`AllowedIPs`).
- **Split Tunnel vs. Full Tunnel**: Split tunnel sends only corporate prefixes over VPN (saving WAN bandwidth, higher endpoint pivot risk); Full tunnel routes `0.0.0.0/0` & `::/0` through corporate inspection/SWG.

Next: [19 - Threat Actors, MITRE ATT&CK, SIEM, and Incident Response](19-threats-mitre-siem-and-incident-response.md)
