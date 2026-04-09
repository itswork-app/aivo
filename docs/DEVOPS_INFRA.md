## 1. Domain & Network Mapping (`aivo.sh`)
Kita menggunakan struktur subdomain yang bersih untuk memisahkan konteks aplikasi dan meningkatkan keamanan (CORS isolation).

| Domain / Subdomain | Application | Target |
| :--- | :--- | :--- |
| **`aivo.sh`** | **B2C Terminal** | Vercel (Production) |
| **`partner.aivo.sh`** | **B2B Dashboard** | Vercel (Production) |
| **`admin.aivo.sh`** | **Mission Control** | Vercel (Strict IP Whitelist) |
| **`api.aivo.sh`** | **Unified Gateway** | Hetzner CCX23 (ElysiaJS) |
| **`docs.aivo.sh`** | **Documentation Hub** | Vercel / Mintlify |
| **`static.aivo.sh`** | **Assets & Metadata** | IPFS Gateway / CDN |

---

## 2. Infrastructure Core
Untuk mendukung arsitektur microservices berbasis **gRPC** dan **Docker**, infrastruktur **aivo.sh** dirancang untuk *High-Availability* dan *Automated Scalability*. Kita menghindari konfigurasi manual untuk mencegah "Configuration Drift".

---

## 2. Deployment Strategy: The Progressive Path
Kita akan menggunakan infrastruktur hibrida untuk memaksimalkan performa dan meminimalkan biaya awal.

### A. Frontend (B2C, B2B, Admin)
- **Target**: **Vercel**
- **Rationale**: Vercel memberikan performa *Edge Runtime* terbaik untuk aplikasi Next.js, manajemen preview branch otomatis, dan global CDN untuk meminimalkan latensi terminal.

### B. Backend Services (Gateway, Agent, Indexer)
- **Genesis Phase (Phase 1: Lean & Mean)**: **Hetzner Cloud CCX23** (Dedicated AMD vCPU).
    - **RPC Layer**: Menggunakan **Premium External RPC** (Ankr, Lava, atau Partner).
    - Menangani RZUNA Indexer awal yang terhubung ke penyedia eksternal.
- **Empire Phase (Phase 2: Sovereignty)**: Migrasi ke **Self-Hosted Bare Metal Node** (Hetzner AX102).
    - Melakukan upgrade infrastruktur saat platform sudah menghasilkan revenue untuk kontrol 10k+ TPS secara mandiri.

---

## 3. Container Orchestration & Environment

---

## 3. CI/CD Pipeline (GitHub Actions)

Setiap *push* ke branch `main` akan memicu pipeline otomatis:

1. **Lint & Type Check**: Menjalankan `bun x lint` dan `bun x tsc` di seluruh monorepo.
2. **Unit & Integration Tests**: Menjalankan test suite untuk Smart Contracts (Foundry) dan Backend Services (Bun Test).
3. **Container Build**: Membuat Docker images menggunakan Multi-stage build untuk ukuran image yang minimal.
4. **Security Scan**: Scanning image untuk celah keamanan (Vulnerability scanning).
5. **Auto-Deploy**: Deployment ke staging/production melalui SSH atau API orchestration.

---

## 4. Observability Stack (Self-Hosted OSS)

Kita menggunakan solusi *Open-Source* yang dapat dijalankan secara mandiri dalam Docker untuk menghindari ketergantungan pada SaaS eksternal berbayar:

- **Prometheus**: Service utama untuk pengumpulan metrik (CPU, RAM, gRPC Latency).
- **Grafana**: Dashboard visualisasi untuk memantau kesehatan seluruh microservices.
- **Grafana Loki**: Sistem agregasi log yang sangat ringan (lebih hemat resource dibanding ELK) untuk debugging microservices.
- **Self-Hosted Strategy**: Seluruh stack ini berjalan sebagai container tersendiri di dalam jaringan backend kita, memastikan data observabilitas tetap dalam kontrol penuh.

---

## 5. Security & Authentication (KMS & Privy Integration)

Keamanan infrastruktur dan otonomi dompet admin dikelola oleh kombinasi HSM Cloud dan Privy:

- **Google Cloud KMS (Enterprise HSM)**: Seluruh kunci utama untuk otoritas "God Mode" dan *Backend Multi-Sig* dititipkan di Google Cloud Key Management Service. Sistem tidak pernah mengekspos *Private Key* secara langsung. *Backend* menggunakan pustaka `viem` untuk mengirim *hash* transaksi ke GCP, KMS memberikan sinergi kriptografi (secp256k1) kembali ke *backend* untuk dijajakan ke jaringan Monad. Lapisan ini memastikan keamanan fisik dan pembatasan peran (*IAM Hierarchy*).

- **Unified Auth (Privy)**: Integrasi Privy untuk *Social Login* dan *Embedded Wallets*. User mendapatkan fleksibilitas login namun tetap memegang kunci privat mereka.
- **Session-based One-Click Trading (CEX UX)**: Untuk kenyamanan setara CEX, kita menggunakan **Session Keys**. User hanya perlu memberikan tanda tangan digital **sekali** di awal sesi (misal: saat membuka terminal) untuk mengizinkan aplikasi melakukan trade secara otonom dalam parameter tertentu (waktu, kontrak DEX, dan limit volume). Eksekusi "Snipe" selanjutnya berjalan instan (One-Click) tanpa popup konfirmasi.
- **VPC Isolation**: Microservices (Agent, Indexer, DB) berada di dalam private network, hanya Gateway yang terbuka ke publik dan divalidasi oleh session token Privy.
- **SSH Hardening**: Akses ke server produksi hanya melalui VPN dan kunci SSH yang dikelola secara ketat.

---

## 6. Disaster Recovery Plan
- **Database Backups**: Backup PostgreSQL otomatis setiap 6 jam ke storage eksternal (S3).
- **Point-in-Time Recovery**: Kemampuan untuk mengembalikan state database ke menit tertentu jika terjadi manipulasi data.
- **Fallback RPC**: Memiliki daftar 3+ Monad RPC provider jika penyedia utama mengalami gangguan.

---

> [!TIP]
> **Zero-Downtime Migration**: Kita akan menggunakan strategi *Blue-Green Deployment* untuk memastikan terminal tetap aktif saat kita merilis fitur baru atau update smart contract.

---

> [!NOTE]
> **Conclusion of Core Documentation**: Kita telah menuntaskan 10 dokumen utama. Apakah ada skenario spesifik (misal: *Edge cases* rugpull rumit) yang ingin Anda rincikan, atau kita masuk ke fase kesimpulan dokumentasi?
