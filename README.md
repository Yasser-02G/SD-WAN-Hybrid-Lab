# 🛡️ SD-WAN Hybrid Lab — (GNS3)

> **Final Year Project (PFE) — Master TRC**
>
> Design, Benchmark and Implementation of a Hybrid SD-WAN Architecture using **VyOS 1.5** (transport plane) and **FortiGate 7.6.7** (security plane), validated in GNS3 simulation.

---

## 📋 Table of Contents

- [Architecture Overview](#-architecture-overview)
- [Project Structure](#-project-structure)
- [Lab Environment](#-lab-environment)
- [Configuration Order](#-configuration-order)
- [IP Addressing Plan](#-ip-addressing-plan)
- [Key Design Decisions](#-key-design-decisions)
- [Results](#-results)
- [Author](#-author)

---

## 🏗️ Architecture Overview

This lab implements a **Hub-and-Spoke SD-WAN** for BMCE Bank of Africa, separating two functional planes:

| Plane         | Technology                 | Role                                                  |
| ------------- | -------------------------- | ----------------------------------------------------- |
| **Transport** | VyOS 1.5 (open-source)     | Multi-ISP WAN, IPsec IKEv2 VTI tunnels, BGP eBGP, BFD |
| **Security**  | FortiGate 7.6.7 (Fortinet) | NGFW, firewall policies, FortiManager/FortiAnalyzer   |

**Three WAN transports** are simulated with realistic tc/netem quality profiles:

| Transport         | Latency       | Loss | BGP Priority |
| ----------------- | ------------- | ---- | ------------ |
| Fibre (Primary)   | 5 ms ± 1 ms   | 0.1% | Weight 300   |
| MPLS (Secondary)  | 15 ms ± 3 ms  | 0.5% | Weight 200   |
| 4G/LTE (Tertiary) | 50 ms ± 20 ms | 2.0% | Weight 100   |

### Topology

![Network Topology](Docs/Screenshots/topology.png)

### FortiManager Dashboard

![FortiManager Dashboard](Docs/Screenshots/fortimanager-dashboard.png)

---

## 📁 Project Structure

```
SD-WAN-Hybrid-Lab/
│
├── Configs/
│   ├── vyos/
│   │   ├── vyos-hub.sh              # Hub transport router (AS 65000)
│   │   ├── vyos-rabat.sh            # Rabat spoke router  (AS 65101)
│   │   ├── vyos-agadir.sh           # Agadir spoke router (AS 65102)
│   │   └── isp-cloud-routers.sh     # Cloud-Fibre / Cloud-MPLS / Cloud-4G + tc/netem
│   │
│   └── fortigate/
│       ├── forti-hub.conf           # FortiGate Hub Casablanca
│       ├── forti-spoke-rabat.conf   # FortiGate Spoke Rabat
│       └── forti-spoke-agadir.conf  # FortiGate Spoke Agadir
│
├── Docs/
│   ├── ip-addressing-plan.md        # Complete IP plan (physical + VTI + LAN + BGP AS)
│   └── Screenshots/
│       ├── topology.png             # GNS3 full topology diagram
│       └── fortimanager-dashboard.png
│
├── GNS3 project files/              # (gitignored — see note below)
│   ├── CH5-LAB.gns3
│   └── project-files/
│       ├── builtin/
│       ├── captures/
│       │   └── VyOS-Rabat_Ethernet0_to_Cloud-Fibre_Ethernet1.pcap
│       ├── images/
│       └── vpcs/
│
├── Images/                          # (gitignored — VM disks & ISOs, too large for Git)
│   ├── Fortinet/
│   │   ├── empty30G.qcow2
│   │   ├── fortigate.gns3a
│   │   ├── FAZ_VM64_KVM-v7.6.7.M-build3737-FORTINET.out.kvm/
│   │   ├── FGT_VM64_KVM-v7.6.7.M-build3704-FORTINET.out.kvm/
│   │   └── FMG_VM64_KVM-v7.6.7.M-build3737-FORTINET.out.kvm/
│   └── VyOS/
│       └── vyos-1.5-stream-2025-Q2-generic-amd64.iso
│
├── Tests/
│   └── failover-test.sh             # Failover test procedure (BFD + BGP)
│
├── .gitignore
└── README.md
```

> **Note on large binaries:** `GNS3 project files/` and `Images/` contain multi-gigabyte VM disks (`.qcow2`), ISOs, and packet captures that exceed GitHub's file size limits and aren't useful for reviewers. They're excluded via `.gitignore`. Only the lightweight, text-based artifacts (configs, scripts, docs, screenshots) are versioned in this repository. The FortiGate/FortiManager/FortiAnalyzer and VyOS images can be downloaded directly from [Fortinet Support](https://support.fortinet.com) and the [VyOS downloads page](https://vyos.io/getting-started) respectively.

---

## 🧪 Lab Environment

| Component            | Version / Details                    |
| -------------------- | ------------------------------------ |
| **GNS3**             | 2.x with QEMU/KVM backend            |
| **VyOS**             | 1.5-stream-2025-Q2-generic-amd64.iso |
| **FortiGate VM**     | FGT_VM64_KVM-v7.6.7.M-build3704      |
| **FortiManager VM**  | FMG_VM64_KVM-v7.6.7.M-build3737      |
| **FortiAnalyzer VM** | FAZ_VM64_KVM-v7.6.7.M-build3737      |
| **Host OS**          | Linux KVM (GNS3 server)              |

> **Note on FortiGate VM Trial License**: FortiGate VM Trial is limited to 3 interfaces per instance. This architectural constraint motivated the transport/security plane separation. Each FortiGate uses only 2 interfaces (1 WAN + 1 LAN), fully compliant with the trial license.

---

## ⚙️ Configuration Order

Apply configurations in this exact order to ensure connectivity at each step:

```
Step 1 ── ISP Cloud Routers  →  Configs/vyos/isp-cloud-routers.sh
             ↓ Verify: ping between Hub and Cloud routers
Step 2 ── VyOS-Hub            →  Configs/vyos/vyos-hub.sh  (interfaces + static routes)
             ↓ Verify: ping Hub ↔ Cloud-Fibre/MPLS/LTE
Step 3 ── Forti-Hub           →  Configs/fortigate/forti-hub.conf
             ↓ Verify: ping 172.16.0.1 ↔ 172.16.0.2
Step 4 ── VyOS-Rabat          →  Configs/vyos/vyos-rabat.sh (interfaces + static routes)
Step 5 ── Forti-Spoke-Rabat   →  Configs/fortigate/forti-spoke-rabat.conf
             ↓ Verify: ping 10.20.1.1 ↔ 10.20.1.2
Step 6 ── VyOS-Agadir         →  Configs/vyos/vyos-agadir.sh
Step 7 ── Forti-Spoke-Agadir  →  Configs/fortigate/forti-spoke-agadir.conf
Step 8 ── IPsec VTI tunnels   →  Configs/vyos/vyos-hub.sh (IPsec + VTI section)
             ↓ Verify: run show vpn ipsec status (on Hub & Spokes)
Step 9 ── BGP eBGP            →  Configs/vyos/vyos-hub.sh + vyos-rabat.sh (BGP section)
             ↓ Verify: run show ip bgp summary — Established
Step 10 ─ BGP route-maps      →  Configs/vyos/vyos-hub.sh (PREF-FIBRE / PREF-MPLS / PREF-LTE)
Step 11 ─ BFD                 →  Configs/vyos/vyos-hub.sh + spoke configs (BFD section)
             ↓ Verify: run show bfd peers — all Up
Step 12 ─ Failover test       →  Tests/failover-test.sh
```

---

## 📊 IP Addressing Plan

See [`Docs/ip-addressing-plan.md`](Docs/ip-addressing-plan.md) for the full table.

**Quick reference:**

```
Management :  192.168.100.0/24  (FortiManager .10 / FortiAnalyzer .20)
LAN Rabat  :  192.168.1.0/24
LAN Agadir :  192.168.2.0/24

VTI Hub-Rabat  :  10.254.1.x (Fibre) / 10.254.2.x (MPLS) / 10.254.3.x (LTE)
VTI Hub-Agadir :  10.254.4.x (Fibre) / 10.254.5.x (MPLS) / 10.254.6.x (LTE)
```

---

## 🔑 Key Design Decisions

### 1. Why VyOS for the Transport Plane?

FortiGate VM Trial is limited to 3 interfaces. The Hub needs 7 (3 ISP + 1 LAN + 1 FortiGate transit + FortiManager + FortiAnalyzer). VyOS has no interface limit and supports BGP, IPsec IKEv2, BFD natively.

### 2. Why BGP eBGP (not OSPF)?

BGP per-neighbor route-maps allow fine-grained path preference (weight per ISP). OSPF cost is less flexible for multi-transport SD-WAN failover policy.

### 3. Why BFD over BGP keepalives?

Default BGP hold-time = 90 seconds → failover ~3 min. BFD detects link failure in **150–500 ms**, enabling near-instant path switchover.

### 4. IPsec IKEv2 per transport (not aggregate)

Three independent VTI tunnels (Fibre/MPLS/LTE) allow BGP to independently monitor each path and use route-maps to prefer or deprioritize each transport without affecting the others.

---

## 📈 Results

| Metric         | VPLS (Baseline)          | SD-WAN Hybrid         | Improvement    |
| -------------- | ------------------------ | --------------------- | -------------- |
| Failover time  | 240 ms (24 packets lost) | **20 ms** (2 packets) | **×12 faster** |
| Provisioning   | 4–24 weeks (MPLS)        | **< 30 min** (ZTP)    | **−85%**       |
| App visibility | Layer 2 (blind)          | **Layer 7** (DPI)     | ✅             |
| Path selection | Static                   | **Dynamic** (BFD+BGP) | ✅             |
| Encryption     | Operator-managed         | **AES-256 IKEv2**     | ✅             |

---

## 👤 Author

**Yasser** — Network & Security Engineer

🔗 GitHub: [@Yasser-02G](https://github.com/Yasser-02G)

Feel free to open an _issue_ or a _pull request_ if you have suggestions to improve this project.

---

## ⚠️ Disclaimer

This lab is built for **academic and research purposes** only, using legally obtained trial licenses from Fortinet. All configurations target an intentionally vulnerable/controlled GNS3 environment. Do not use these configurations on production networks without proper security review.
