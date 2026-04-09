# 📚 Aivo.sh Documentation Hub
**Deployment:** [docs.aivo.sh](https://docs.aivo.sh)
**Version:** 1.0 (Apple-Standard/Premium)
**Welcome to the Shovel Provider Documentation.**

Dokumen ini adalah pusat navigasi untuk seluruh spesifikasi teknis, ekonomi, dan operasional platform **aivo.sh** di Jaringan Monad.

---

## 🧭 Navigasi Berdasarkan Audiens

### 🏛️ Dokumen Induk
- **[MASTER BLUEPRINT V2.1](file:///home/kangza/workspace/aivo/docs/MASTER_BLUEPRINT.md)**: Konstitusi tertinggi proyek, mencakup Visi, Arsitektur, dan Struktur Repository.

### 🚀 Untuk Mitra B2B (Developers)
Jika Anda ingin membangun di atas infrastruktur Aivo atau menggunakan data kami:
- **[B2B SDK Specification](file:///home/kangza/workspace/aivo/docs/B2B_SDK_SPEC.md)**: Panduan integrasi Launchpad-in-a-box.
- **[gRPC API Definitions](file:///home/kangza/workspace/aivo/docs/GRPC_SPEC.md)**: Dokumentasi teknis untuk Indexer dan Agent API.
- **[Indexer Deep Dive](file:///home/kangza/workspace/aivo/docs/INDEXER_DEEP_DIVE.md)**: Memahami bagaimana sistem melayani data 10k+ TPS.

### 🛡️ Untuk Tim Internal (Admins)
Panduan operasional dan manajemen risiko:
- **[Mission Control Spec](file:///home/kangza/workspace/aivo/docs/ADMIN_GOD_MODE_SPEC.md)**: Panduan penggunaan God Mode dan RBAC.
- **[DevOps & Infrastructure](file:///home/kangza/workspace/aivo/docs/DEVOPS_INFRA.md)**: Setup server, Docker, dan sistem monitoring (Loki/Grafana).

### 📐 Untuk Auditor & Ahli Ekonomi
Detail logika di balik "Stable Engine" Aivo:
- **[Smart Contract Math](file:///home/kangza/workspace/aivo/docs/SMART_CONTRACT_MATH.md)**: Formula Bonding Curve, Virtual Liquidity, dan Fee distribution.
- **[Technical Contract Spec](file:///home/kangza/workspace/aivo/docs/TECH_SPEC_CONTRACTS.md)**: Arsitektur Solidity, Factory, Arena, dan Vault.
- **[Tokenomics & Real Yield](file:///home/kangza/workspace/aivo/docs/TOKENOMICS_REAL_YIELD.md)**: Jalur distribusi dividen MON dan utilitas $AIVO.

### 🎨 Untuk UI/UX & Game Designer
Visi visual dan interaksi terminal:
- **[UI/UX Specification](file:///home/kangza/workspace/aivo/docs/UI_UX_SPEC.md)**: Desain ML-Style, Bottom Nav, dan Tactical Feedback.
- **[GTM & Season 1 Logic](file:///home/kangza/workspace/aivo/docs/GTM_SEASON_1.md)**: Mekanisme Ranked, Leveling, dan Anti-Wash Trading.

---

## 🧠 Core Intelligence: Eliza OS
Memahami bagaimana AI Agent bekerja sebagai asisten trading:
- **[AI Agent Specification](file:///home/kangza/workspace/aivo/docs/AI_AGENT_SPEC.md)**: Persona dan logika dasar agen.
- **[AI Agent Deep Dive](file:///home/kangza/workspace/aivo/docs/AI_AGENT_DEEP_DIVE.md)**: Strategi RAG, Plugin Monad, dan otonomi agen.

---

## 🛠️ Data Infrastructure
- **[Database & API Design](file:///home/kangza/workspace/aivo/docs/DB_API_DESIGN.md)**: Skema Drizzle ORM dan alur autentikasi Privy.
- **[Zod Schema Validation](file:///home/kangza/workspace/aivo/docs/ZOD_SCHEMAS.md)**: Standarisasi tipe data antar layanan.

---

> [!TIP]
> **Pro-Tip for B2B Partners**: Gunakan **`plugin-aivo-sdk`** untuk mengintegrasikan fungsionalitas Arena langsung ke dalam dApp Anda hanya dengan 5 baris kode.

---

> [!NOTE]
> **Source of Truth**: Seluruh dokumen ini saling terhubung. Perubahan pada satu dokumen (misal: Smart Contract Math) akan secara otomatis menjadi referensi bagi logika di dokumen lain melalui **[MASTER BLUEPRINT](file:///home/kangza/workspace/aivo/docs/MASTER_BLUEPRINT.md)**.
