# ⚔️ AIVO.SH: The Shovel Provider of Monad Network

> [!IMPORTANT]
> **🤖 AI AGENT MANDATORY PROTOCOL**: 
> This project follows the **"Docs as Law, CI/CD as Judge"** principle. Before editing any code or proposing solutions, you **MUST** read the sovereign rules in **[.aivo/SOVEREIGN_RULES.md](file:///home/kangza/workspace/aivo/.aivo/SOVEREIGN_RULES.md)** and the entire documentation in **[/docs](file:///home/kangza/workspace/aivo/docs/)**. No code changes without documentation alignment. 100% test coverage is mandatory.

**"Jangan hanya ikut bertarung, jadilah pemilik arenanya."**

Aivo.sh adalah ekosistem trading *mobile-first* berkinerja tinggi yang dirancang khusus untuk Jaringan Monad. Kami menggabungkan kecepatan blockchain Monad dengan kecerdasan AI Eliza OS dan sistem peringkat bergaya gaming (Mobile Legends) untuk menciptakan terminal trading paling adiktif dan aman di dunia Web3.

---

## 🧭 Documentation Index (The Constitution)

Gunakan daftar ini sebagai navigasi utama untuk memahami seluruh aspek platform. Semua dokumen di bawah ini adalah "Undang-Undang" yang mengikat proses pengembangan.

### 🏛️ Core Vision
- **[Master Blueprint V2.5](docs/MASTER_BLUEPRINT.md)**: Versi final dengan sistem Gamifikasi ML-Style & Multi-Layer Distribution.

### 📐 Technical & Mathematics
- **[Smart Contract Technical Spec](docs/TECH_SPEC_CONTRACTS.md)**: Arsitektur Solidity, Factory, Arena, dan Vault.
- **[Bonding Curve Math](docs/SMART_CONTRACT_MATH.md)**: Formula Linear, Virtual Monad (Cushion), dan integrasi harga.
- **[Indexer Deep Dive (RZUNA)](docs/INDEXER_DEEP_DIVE.md)**: Arsitektur Dual-Track (Arena + Ambient) & OHLCV Aggregator.
- **[Dual-Track Architecture](docs/DUAL_TRACK_ARCHITECTURE.md)**: Strategi integrasi jembatan likuiditas Ambient Finance.
- **[Market Intelligence Spec](docs/MARKET_INTELLIGENCE_SPEC.md)**: Strategi monetisasi & bucket-data OHLCV.

### 🧠 AI & Intelligence (Eliza OS)
- **[AI Agent Deep Dive](docs/AI_AGENT_DEEP_DIVE.md)**: Strategi RAG, Plugin Monad, dan framework analisis "Triple-Check".
- **[AI Agent Persona Spec](docs/AI_AGENT_SPEC.md)**: Karakteristik Rug Hunter, Hype-Man, dan Profit Maximizer.

### 💰 Economics & Growth
- **[Tokenomics & Real Yield](docs/TOKENOMICS_REAL_YIELD.md)**: Mekanisme $AIVO, Graveyard Recycling, dan dividen MON.
- **[GTM & Season 1 Logic](docs/GTM_SEASON_1.md)**: Sistem peringkat ala Mobile Legends, XP, dan mekanisme reset musim.

### 🛡️ Security, Governance & Fallback
- **[Security Architecture](docs/SECURITY_ARCHITECTURE.md)**: "Triple-Shield" model.
- **[Governance & Voting](docs/GOVERNANCE_SPEC.md)**: $AIVO Power & Timelocks.
- **[Resilience & Fallback](docs/RESILIENCE_AND_FALLBACK.md)**: High-availability strategy.
- **[Genesis Runbook](docs/GENESIS_RUNBOOK.md)**: First 24H ($AIVO Fair Launch).
- **[DevOps & Deployment](docs/DEVOPS_INFRA.md)**: Vercel, Hetzner, and Subdomains.
- **[Testing & QA Strategy](docs/TESTING_AND_QA_STRATEGY.md)**: "The Judicial Pipeline".
- **[Mission Control](docs/ADMIN_GOD_MODE_SPEC.md)**: Admin Dashboard & RBAC.

### 🛠️ Developer & Design
- **[AivoPay POS Deep-Dive](docs/AIVOPAY_POS_DEEP_DIVE.md)**: RWA Integration.
- **[B2B SDK Specification](docs/B2B_SDK_SPEC.md)**: Integration guide.
- **[UI/UX Technical Spec](docs/UI_UX_SPEC.md)**: Visual terminal specs.
- **[Zod Schema Validation](docs/ZOD_SCHEMAS.md)**: Type standardization.
- **[Legal Framework & License](docs/LEGAL_AND_LICENSE.md)**: Proprietary License & Disclaimers.

---

## 🏗️ Repository Structure (v2.1)
```text
/aivo
├── apps/               # Next.js Apps (Drizzle ORM) & Go Indexer
├── packages/           # Shared logic, DB, & Proto
├── docs/               # The "Law" (Documentation Hub)
├── docker-compose.yml  # Local stack (TimescaleDB-HA)
└── turbo.json          # Monorepo Pipeline
```

---

> [!IMPORTANT]
> **Zero Drift Philosophy**: Perubahan pada kode tanpa pembukaan "Undang-Undang" (Dokumentasi) terlebih dahulu adalah tindakan ilegal. Seluruh ekosistem ini dijaga oleh **GitHub Actions (The Judge)**.
