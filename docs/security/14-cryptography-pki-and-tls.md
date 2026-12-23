---
title: "14 - Cryptography, PKI, Certificates, and TLS 1.3"
category: "security"
tags:
  - security-plus
  - cryptography
  - pki
  - tls
  - certificates
---

# 14 - Cryptography, PKI, Certificates, and TLS 1.3

## 1. Choosing the Right Cryptographic Primitive

| Primitive Class | Security Goal | Modern Standard Examples | Legacy / Broken (Never Use) |
| :--- | :--- | :--- | :--- |
| **Symmetric AEAD** | Bulk **Confidentiality + Integrity** (fast, shared secret key) | `AES-128/256-GCM`, `ChaCha20-Poly1305` | `DES`, `3DES`, `RC4`, `AES-ECB` |
| **Asymmetric Key Exchange** | Establish shared secret over untrusted network (**Forward Secrecy** when ephemeral) | `X25519` (`ECDHE`), `ML-KEM` (`Kyber`, post-quantum) | Static RSA key transport (no PFS!) |
| **Digital Signatures** | **Authentication + Integrity + Non-Repudiation** (sign with **Private Key**, verify with **Public Key**) | `Ed25519`, `ECDSA (P-256/P-384)`, `RSA-PSS`, `ML-DSA` | `RSA-PKCS#1 v1.5 + SHA-1`, `DSA` |
| **Cryptographic Hash** | Fixed-size one-way digest (integrity verification) | `SHA-256`, `SHA-384`, `SHA-3`, `BLAKE3` | `MD5`, `SHA-1` (collision broken) |
| **MAC / Keyed Hash** | Authenticity + Integrity with shared secret | `HMAC-SHA256` | Raw `HASH(secret \|\| msg)` (length-extension bug) |
| **Password KDF** | Slow, salted, memory-hard password storage | `Argon2id`, `bcrypt`, `scrypt`, `PBKDF2-HMAC-SHA256` | Unsalted or fast `SHA-256(password)` |

> **Exam Key**:
> - **Encrypting to a recipient**: Encrypt with recipient's **Public Key** -> only recipient's **Private Key** decrypts (Confidentiality).
> - **Signing a message / certificate**: Sign digest with sender's **Private Key** -> anyone verifies with sender's **Public Key** (Integrity + Authenticity + **Non-Repudiation**).

## 2. Public Key Infrastructure (`PKI`) & X.509 Lifecycle

1. **Offline Root CA** (air-gapped HSM) signs **Online Intermediate Issuing CAs** -> Intermediate CAs sign leaf server/client **X.509 Certificates** (if an Intermediate CA is compromised, only that intermediate is revoked instead of re-bootstrapping every OS trust store).
2. **CSR (`Certificate Signing Request`, PKCS#10)**: Generated on the server after creating its keypair; sends **Public Key + Subject / SAN (`Subject Alternative Name`)** to the CA. **The private key NEVER leaves the server.**
3. **Certificate Formats**:
   - `.pem` / `.crt`: Base64 ASCII (`-----BEGIN CERTIFICATE-----`).
   - `.der` / `.cer`: Binary ASN.1 DER encoding.
   - `.pfx` / `.p12` (`PKCS#12`): Encrypted archive bundling certificate chain **plus private key**.
4. **Revocation Checking**:
   - **CRL (`Certificate Revocation List`)**: Large signed list downloaded periodically; slow and stale.
   - **OCSP (`Online Certificate Status Protocol`)**: Real-time CA query per serial, but adds latency, privacy leak, and soft-fail risk.
   - **OCSP Stapling (Best Practice)**: The **web server itself** fetches a short-lived CA-signed OCSP timestamp and staples it directly inside the TLS handshake!

## 3. TLS 1.3 Handshake (`1-RTT`, Forward Secrecy by Default)

TLS 1.3 removed all static RSA / CBC / SHA-1 cipher suites, encrypts server certificates during the handshake, and completes in **1 RTT**:
1. **ClientHello**: Supported AEAD cipher suites + **`key_share`** (`X25519` ephemeral public share) + **`SNI`** (Server Name Indication) + `ALPN` (`h2`, `http/1.1`).
2. **ServerHello + EncryptedExtensions + Certificate + CertificateVerify + Finished**: Server returns its ephemeral `key_share` (both sides immediately derive session keys via `HKDF`), sends its X.509 chain encrypted, and signs the handshake transcript (`CertificateVerify`) proving private-key possession.
3. **Client Finished + Application Data**: Client verifies CA chain, SAN hostname, validity window, and signature, then transmits encrypted HTTP data immediately.
4. **mTLS (Mutual TLS)**: Server additionally sends `CertificateRequest`, and the client presents its own X.509 certificate + `CertificateVerify` - standard for Zero-Trust service-to-service APIs.

Next: [15 - IAM, AAA, Zero Trust, and VPN Architecture](15-iam-zero-trust-and-vpn-architecture.md)
