# ⚔️ MASTER BLUEPRINT: ANTIGRAVITY (aivo.sh) - V2.0 (Microservices Edition)

**Core Vision:** "The Shovel Provider of Monad Network."
*Jangan hanya ikut bertarung, jadilah pemilik arenanya.*

**Key Integration:** "Every failure feeds the $AIVO ecosystem."

## 1. STRUKTUR EKOSISTEM (The Unified Hub)
Platform tidak hanya menyediakan satu layanan, tapi tiga pilar yang saling mengunci:

- **Pilar 1: The Arena (B2C)**: Terminal trading bergaya gaming (ML-Style) yang menggunakan model **Stable Linear** dengan **"Bantalan" (Cushion)** harga.
- **Pilar 2: The Infrastructure (B2B)**: Penjualan akses API Indexer harga real-time dan SDK Launchpad-in-a-box untuk developer pihak ketiga.
- **Pilar 3: The Engine ($AIVO)**: Token platform yang bertindak sebagai "Gas" dan "Shares" (saham) dari seluruh keuntungan ekosistem.
- **Pilar 4: AivoPay (Gateway RWA)**: Gerbang pembayaran digital-ke-fisik yang memungkinkan $AIVO digunakan di gedung, hotel, dan merchant fisik.
- **Pilar 5: Mission Control (Admin)**: Dashboard "God Mode" untuk pengawasan operasional dan manajemen risiko.

```mermaid
graph TB
    User((User)) <--> Gateway[Elysia Gateway]
    Gateway <--> Indexer[RZUNA Indexer]
    Gateway <--> Agent[Eliza OS AI]
    Gateway <--> Contracts[Monad Smart Contracts]
    
    Admin((Admin/God)) --> MissionControl[Mission Control UI]
    MissionControl --> Gateway
    MissionControl --> Contracts
    
    Contracts -.->|Events| Indexer
```


## 2. REVENUE STREAM TERPADU (Unified)

| Jalur Pendapatan | Input / Mekanisme | Output / Destinasi |
| :--- | :--- | :--- |
| **Summoning** | Creation Fee (**200 MON**). | **100% Platform Revenue (Murni).** |
| **PvP Arena** | 1.2% Trading Fee. | **0.7% Platform Revenue**, 0.5% Ecosystem Pool (25/25/20/20/10). |
| **Graduation** | Migration Tax (**5,000 MON**). | **100% Platform Revenue (Murni).** |
| **Ambient Bridge** | 0.1% Convenience Fee on Ambient Swaps. | **0.1% Platform Revenue (Murni).** |
| **B2B Service** | API/SDK Subscription. | **50% Platform Revenue**, 50% $AIVO Buy-back & **Time-Lock**. |
| **The Graveyard** | Sisa Likuiditas (MONAD) & Seized Traders. | **10% Platform Fee**, 90% Ecosystem Pool ($AIVO 25/25/20/20/10). |
| **LP Management** | Fee dari DEX Luar. | **10% Platform Fee (Murni)**, 90% $AIVO Stakers. |

## 3. MEKANISME GRAVEYARD LIQUIDITY RECYCLING
Ini adalah jantung dari ekonomi $AIVO. Sisa likuiditas (MONAD) dari token yang mati (baik di fase Arena maupun fase Post-Graduate) dialokasikan 100% untuk pertumbuhan platform:

**A. Di Fase Arena (Token Gagal Lulus)**
Jika token gagal mencapai target dalam 7 hari, seluruh sisa MON di bonding curve ditarik:
- **Creator Soft Landing**: 75% dari nilai token terkunci dikembalikan dalam bentuk **MON Cash**.
- **Platform Sovereign Seizure**: 25% sisanya dari nilai token terkunci disita **100% untuk Platform Treasury** (Murni).
- **Socialized Seizure**: Seluruh sisa MON milik Trader disita dan dikirim ke Vault untuk dibagi **10% Platform / 90% Ecosystem**.
- **The Digital Memento (Hiasan)**:
    - Token yang sisa di wallet user tidak dihapus, melainkan tetap ada sebagai koleksi sejarah (Zero Liquidity).
    - Status token di Terminal Aivo ditandai sebagai **[GRAVEYARD/DEAD]**.

**B. Di Fase Post-Graduate (Token Lulus Tapi Mati)**
Jika volume perdagangan di DEX Ambient turun di bawah threshold selama **14-30 hari** (dipantau secara otonom oleh **Eliza OS**):
- **The Liquidity Reclamation (The Reaper)**: Eliza OS memicu penarikan sisa LP dari Ambient menggunakan fungsi `reclaimGraduateLiquidity` di AivoVault (memerlukan persetujuan Mission Control Multi-sig).
- **The $AIVO Influx (The Injection)**: 
    - Seluruh MONAD hasil penarikan disuntikkan **100% ke dalam LP $AIVO/MONAD** melalui fungsi `enforceRisingPriceFloor`.
    - **Carcass Collection**: Sisa token proyek yang mati disita **di dalam Vault** sebagai koleksi sejarah platform.
- **Protokol Re-Inkarnasi (The Risen Dead)**: 
    - Jika suatu saat pihak eksternal menyuntikkan likuiditas baru yang besar ke arah "Bangkai" tersebut, Platform berhak melakukan **Re-Injection** menggunakan stok token yang disita untuk menstabilkan pasar, namun Platform berhak mengambil **10% platform tax** dari setiap nilai likuiditas yang bangkit kembali.

## 4. ROLE & INTEGRASI TOKEN $AIVO DALAM OPERASIONAL
Token $AIVO adalah pusat gravitasi. Semua aktivitas di platform harus memperkuat nilai $AIVO.

- **The Collateral (Jaminan)**: Semakin besar likuiditas $AIVO yang terkumpul dari hasil "Graveyard", semakin stabil nilai token platformmu untuk digunakan sebagai alat pembayaran di ekosistem B2B.
- **The Magnet (Staking & Real Yield)**: Karena $AIVO Stakers mendapatkan hasil curian dari "Graveyard" (Real Yield berupa deviden MON murni), orang akan berebut membeli $AIVO setiap kali ada token besar yang masuk kuburan.
- **The Expansion Lock**: Platform menggunakan sisa likuiditas Graveyard & B2B Revenue untuk membeli $AIVO dan menguncinya sebagai **Aset Ekspansi**. Dana ini disiapkan untuk **AivoDEX Migration** dan kolateral pendanaan **Aset Fisik (RWA)** seperti gedung dan jaringan perhotelan Aivo.
- **The RWA Vision (2027)**: Menjadikan $AIVO sebagai alat pembayaran sah di ekosistem fisik Aivo, didukung oleh gateway **AivoPay**.
- **B2B Utility**: Developer yang ingin menggunakan API/SDK aivo.sh mendapatkan diskon signifikan jika membayar dengan $AIVO atau melakukan holding dalam jumlah tertentu.

## 5. LOGIKA PERMAINAN (Ranked 30 Hari)

- **Siklus**: 1 Musim = 30 Hari.
- **Siklus**: 1 Musim = 30 Hari.
- **The Sovereign Loop (Rewards 25/25/20/20/10 in $AIVO)**:
    - **The Warriors (25%)**: Berdasarkan **Trading Volume**. Peringkat kontribusi likuiditas.
    - **The Strategists (25%)**: Berdasarkan **Net PnL**. Peringkat efisiensi strategi trading.
    - **The Support (20%)**: Berdasarkan **$AIVO Staking**. Kontribusi stabilitas harga token platform.
    - **The Summoners (20%)**: Berdasarkan **Creation Success**. Performa token yang diciptakan.
    - **The Floor Guard (10%)**: **Auto-LP & Platform Growth**. Dana otomatis untuk menjaga harga lantai $AIVO.
- **Rank Progression**: Warrior → Epic → Mythic (Berlaku untuk seluruh pilar).
- **Consolidated Rewards**: Seluruh hadiah didistribusikan eksklusif dalam bentuk **$AIVO**.

## 6. INFRASTRUKTUR TEKNIS (The Tech Stack)

### Distributed Architecture & Containerization
- **Microservices**: Sistem dipecah menjadi layanan independen untuk skalabilitas ekstrem.
- **Docker**: Containerization untuk setiap service agar konsistensi di development & production terjamin.
- **gRPC (ConnectRPC)**: Protokol komunikasi antar-layanan super cepat menggunakan HTTP/2 dan Protocol Buffers.
- **Turbo Repo**: Manajemen monorepo untuk mengelola multi-container development.
- **Bun**: Runtime utama untuk semua microservices berbasis TS.

### The Services (Micro-Services)
Kita menggunakan arsitektur 4-Pilar untuk skalabilitas maksimal:

1.  **`apps/terminal` (B2C)**: Next.js + Tailwind (Premium Gaming UI).
2.  **`apps/gateway` (API Hub)**: **Bun + ElysiaJS**. Menangani Auth Privy dan integrasi bisnis.
3.  **`apps/agent` (The Brain)**: **Bun + Eliza OS**. Menangani logika AI.
4.  **`apps/indexer` (The Heart)**: **Go (Golang)**. Engine RZUNA berkinerja tinggi untuk memproses 10k+ TPS Monad.

### Standardized Environment Variables (ENVs)
Semua service wajib mengikuti skema penulisan berikut:
- **`MONAD_*`**: Khusus konfigurasi blockchain (RPC, Chain ID).
- **`AIVO_*`**: Parameter internal platform (Fees, Slopes, Contract Addresses).
- **`INTERNAL_*`**: Port komunikasi gRPC antar-service (50051-50053).
- **`DATABASE_*` / `REDIS_*`**: Koneksi data persistensi.

### Database & Caching
- **PostgreSQL + TimescaleDB**: Relational storage dengan ekstensi time-series untuk performa charting ekstrem.
- **Redis**: Global pub/sub untuk sinkronisasi state antar microservices dan hot-cache.

### Smart Contracts
- **Foundry**: Framework Solidity (Logic tetap sesuai blueprint).

### Frontend
- **Next.js**: High-performance "Gaming-Style" terminal.

## 7. STRUKTUR REPOSITORY (Microservices Layout)
```text
/aivo
├── .github/              # [THE JUDGE] CI/CD Judicial Pipeline (GitHub Actions)
├── apps/
│   ├── terminal/         # [B2C / Vercel] Next.js Terminal Trading
│   ├── partner/          # [B2B / Vercel] Next.js Dashboard Partner
│   ├── admin/            # [ADMIN / Vercel] Next.js Mission Control
│   ├── gateway/          # [API / CCX23] ElysiaJS gRPC Hub & AivoPay
│   ├── agent/            # [AI / CCX23] Eliza OS AI Service
│   └── indexer/          # [ENGINE / CCX23] Go (Golang) RZUNA Indexer
├── packages/
│   ├── contracts/        # [SOURCE] Foundry Solidity Smart Contracts
│   ├── proto/            # [SYNC] ConnectRPC Protocol Buffer Definitions
│   ├── shared/           # [SYNC] Zod Schemas & UCS Generated Types
│   ├── db/               # [DATA] Drizzle Schema & Migrations
│   ├── ui/               # [DESIGN] Shared React Components (Biome)
│   ├── sdk/              # [B2B] Aivo SDK & AivoPay POS Library
│   └── config/           # [SYSTEM] Shared Build Configs (Turbo, Biome)
├── docs/                 # [THE LAW] Central Documentation Hub
├── docker-compose.yml    # [DEV] Local Infrastructure Orchestration
├── turbo.json            # [BUILD] Monorepo Pipeline Config
└── bun.lockb             # [LOCK] Unified Package Lock
```

## 8. STRATEGI MITIGASI RISIKO

- **In-Game Volatility Control**: Penggunaan Kurva Linear (19x Curve) dengan harga awal 0.0001 MON untuk stabilitas.
- **Honeypot-Proof Standard**: Semua token lahir dari `AivoFactory` menggunakan template ERC20 yang tidak bisa dimodifikasi oleh kreator.
- **Creator Commitment**: Penguncian 50% token pembelian awal yang hanya lepas saat Graduation, dengan sistem penalti penyitaan 50% (dari lock) jika gagal.
- **Liquidity Management**: LP proyek yang lulus tidak dibakar, tetapi dikelola oleh AivoVault. Jika token inaktif 30 Hari, mekanisme Graveyard (B) akan diaktifkan secara otomatis (The Liquidity Reclamation).
- **The Judicial Governance**: Menggunakan filosofi **"Docs as Law, CI/CD as Judge"**. Tidak ada kode yang naik ke produksi tanpa melewati pengadilan otomatis GitHub Actions (Lint, Test, Invariant).

## 9. ROADMAP & MILESTONES (The Path to Empire)
Strategi pengembangan dibagi menjadi 5 fase transisi dari digital murni ke dominasi aset fisik.

### Phase 1: Genesis (Q2 2026) - "Opening the Arena"
- **App Launch**: Rilis AivoArena Terminal (Next.js) & gRPC Indexer.
- **Fair Launch**: Peluncuran token **$AIVO** melalui platform sendiri sebagai ajang pembuktian.
- **Intelligence**: Aktivasi Agent **Rug Hunter** (Trust Score v1).
- **Goal**: Mencapai $10M Daily Volume di Monad Network.

### Phase 2: Growth (Q3 2026) - "Multiplying the Shovels"
- **B2B Portal**: Peluncuran API SaaS & SDK Launchpad-in-a-box bagi partner dApp.
- **Season 1 Finals**: Pembagian Prize Pool besar pertama dari hasil Graveyard & Fees.
- **Mission Control**: Aktivasi dashboard admin Multi-sig untuk governance komunitas terbatas.
- **Goal**: 50+ Partner menggunakan infrastruktur Aivo.

### Phase 3: The Bridge (Q4 2026) - "Introducing AivoPay"
- **AivoPay Beta**: Uji coba sistem pembayaran fisik di gedung operasional internal Aivo.
- **POS SDK**: Rilis library untuk integrasi pembayaran di merchant fisik eksternal.
- **Staking Utility Tier**: Unlock fitur AI eksklusif & diskon fisik (Hotel/Stay) bagi staker besar.
- **Goal**: 1,000 MONAD revenue harian hanya dari Biaya Gateway AivoPay.

### Phase 4: Expansion (Q1 2027) - "The Sovereign Transition"
- **AivoDEX Migration**: Memindahkan seluruh Managed LP dari DEX pihak ketiga ke **AivoDEX (Native DEX)**.
- **Expansion Fund Activation**: Penggunaan token yang terkunci di Vault sebagai kolateral ekspansi pembangunan fisik.
- **Goal**: Menjadi DEX terbesar ke-3 di Monad dengan likuiditas termanajemen.

### Phase 5: The Empire (Q2 2027+) - "Physical Kingdom"
- **Hotel Network**: Pembukaan hotel pertama yang menerima **$AIVO** sebagai alat pembayaran utama.
- **Building Governance**: Pemegang token berkontribusi pada keputusan pembangunan properti fisik Aivo.
- **Goal**: Integrasi total antara profit dari aset kripto dan aset real (Gedung/Properti).

---

> [!IMPORTANT]
> **Dynamic Adaptation**: Roadmap ini adalah hukum arah, namun detail teknis dapat disesuaikan oleh **"Mission Control"** jika terjadi perubahan ekstrem pada kondisi pasar Monad, demi menjaga solvabilitas $AIVO.

## 10. CODE GOVERNANCE & UCS PROTOCOL
Untuk mencegah drift antar-layanan, kita menerapkan protokol sinkronisasi otomatis.

### A. Unified Contract Synchronization (UCS)
1. **Source of Truth**: Seluruh kontrak Solidity berada di `packages/contracts` (Foundry).
2. **Automated Trigger**: `bun run sync-contracts` dijalankan setiap kali ABI berubah.
3. **Downstream Sync**:
   - `apps/indexer` <-- Menghasilkan Go Bindings (`abigen`) secara otomatis.
   - `packages/shared` <-- Menghasilkan TypeScript Types (`Typechain`) secara otomatis.
   - `apps/gateway` <-- Memvalidasi kesesuaian Zod Schemas dengan ABI terbaru secara otomatis.

### B. Aivo Coding Standard (Apple-Premium Style)
- **Linter & Formatter**: **Biome** (Strict Mode) untuk kecepatan dan konsistensi.
- **Zero-Trust Validation**: Setiap data yang masuk ke microservice (API/gRPC) **WAJIB** divalidasi menggunakan Zod atau Protobuf.
- **Naming**: `PascalCase` untuk Class/Komponen, `camelCase` untuk fungsi/variabel, `SCREAMING_SNAKE_CASE` untuk Env.
- **Persistence**: **GORM (Go)** digunakan untuk penulisan data masif di Indexer, sementara **Drizzle ORM** digunakan sebagai jembatan TypeScript di Gateway untuk menjaga type-safety.

---

> [!CAUTION]
> **Anti-Drift Policy**: Dilarang keras melakukan hard-code alamat kontrak atau ABI di dalam kode aplikasi. Pelanggaran terhadap UCS Protocol akan menyebabkan kegagalan otomatis pada tahap **"The Judge" (CI/CD)**.
