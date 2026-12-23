---
title: "17 - Cloud Security, SASE, Governance, and Compliance"
category: "security"
tags:
  - security-plus
  - cloud
  - sase
  - governance
  - compliance
  - risk
---

# 17 - Cloud Security, SASE, Governance, and Compliance

## 1. Cloud Shared Responsibility Matrix (`IaaS` vs. `PaaS` vs. `SaaS`)

The customer **always** retains responsibility for **Data, Classification, Identities/Access (`IAM`), and Endpoint Devices**:

| Layer | On-Premises | `IaaS` (EC2 / VMs) | `PaaS` (Managed DB / Workers) | `SaaS` (Workspace / M365) |
| :--- | :--- | :--- | :--- | :--- |
| Data, IAM & Client Endpoints | Customer | **Customer** | **Customer** | **Customer** |
| Application Code & Config | Customer | **Customer** | **Customer** (code) / Shared | Provider (tenant config: Customer) |
| Guest OS & Patching | Customer | **Customer** | Provider | Provider |
| Hypervisor, Physical Network & DC | Customer | Provider | Provider | Provider |

## 2. Modern Edge & Cloud Security Stack

- **`CASB` (Cloud Access Security Broker)**: Sits between users and SaaS apps (via API or inline proxy) to uncover **Shadow IT**, enforce **DLP** (Data Loss Prevention), and govern cloud file sharing.
- **`SWG` (Secure Web Gateway)**: Inspects outbound user web traffic (URL filtering, TLS inspection, malware sandboxing).
- **`ZTNA` (Zero Trust Network Access)**: Per-application identity-aware access broker replacing broad L3 network VPN access.
- **`SASE` (Secure Access Service Edge)**: Converges **SD-WAN** + **Security Service Edge (`SSE`: `SWG` + `CASB` + `ZTNA` + `FWaaS`)** at global PoPs.
- **ICS / SCADA / OT Segmentation**: Isolate industrial `Modbus`/`DNP3` PLCs behind dual-homed **DMZ / Purdue Model** boundaries with unidirectional data diodes where possible; never run aggressive active vulnerability scans directly against fragile legacy PLCs.

## 3. Third-Party Agreements, Risk Responses & Compliance

### Business & Inter-Organization Agreements
- **`SLA` (Service Level Agreement)**: Measurable uptime/response metrics (`99.99%`, `MTTR < 1h`) and financial penalties.
- **`MSA` (Master Service Agreement)**: Umbrella legal contract governing ongoing vendor engagement.
- **`NDA` (Non-Disclosure Agreement)**: Legal confidentiality obligation protecting sensitive information.
- **`MOU` / `MOA`**: Alignment of intent (`MOU`) or formal cooperative obligations (`MOA`) between organizations.
- **`BPA` (Business Partners Agreement)**: Profit/risk sharing and commercial roles between partners.
- **`ISA` (Interconnection Security Agreement)**: Technical security requirements, encryption, and logging rules for linking two organizations' networks.

### Four Risk Treatment Strategies
1. **Mitigate (Reduce)**: Deploy controls (`MFA`, `EDR`, `VLSM/ACLs`) to lower likelihood or impact (`Residual Risk = Inherent Risk - Controls`).
2. **Transfer (Share)**: Shift financial impact via **cyber insurance** or managed service SLAs (reputational/regulatory accountability remains yours!).
3. **Avoid**: Discontinue the risky activity, feature, or market entirely.
4. **Accept**: Formally document and sign off when control cost exceeds `ALE` within leadership's risk appetite.

### Key Compliance & Assessment Terms
- **`PCI-DSS`**: Contractual cardholder data security standard (network segmentation, tokenization, no CVV storage).
- **`HIPAA`** (US Protected Health Information `PHI`), **`GDPR`** (EU personal data privacy, data subject rights, 72-hour breach notification, Data Controller vs. Data Processor), **`SOX`** (public company financial IT controls).
- **`SOC 2 Type I` vs. `Type II`**: Type I audits control *design at a single point in time*; **Type II** audits operational *effectiveness over a 6-12 month observation period*.
- **Team Colors**: **Red Team** (offensive adversary emulation), **Blue Team** (defensive SOC/IR), **Purple Team** (collaborative offensive+defensive detection tuning), **White Team** (exercise referees, rules of engagement, management oversight).

Return to: [CompTIA Security+ Study Blueprint](00-security-plus-sy0-701-blueprint.md)
