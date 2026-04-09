# 📊 Database Schema & API Design
**Version:** 1.0 (Apple-Standard/Premium)
**Status:** Draft for Review

---

## 1. Data Philosophy
**aivo.sh** mengadopsi arsitektur data hibrida. Kebenaran utama (*Source of Truth*) berada di Monad Blockchain, namun untuk performa terminal bergaya gaming, database **PostgreSQL + TimescaleDB** bertindak sebagai peranti persistensi time-series, didukung oleh **Redis** sebagai *high-speed cache*.

---

## 2. Core Database Schema (Drizzle ORM)

### A. User & Authentication (Privy)
Tabel ini mengelola identitas dan kemajuan pemain dengan integrasi **Privy** untuk keamanan maksimal.
- **`users`**: `id`, `wallet_address`, `username`, `total_xp`, `current_rank_id`, `current_stars`, `protection_points`, `role` (USER/MODERATOR/FINANCE/TECHNICAL/MARKETING/INVESTOR/SUPER_ADMIN), `created_at`.
- **Auth Flow (CEX Experience)**: 
    - Login via **Privy** (Embedded Wallet / Social).
    - Session divalidasi oleh Gateway menggunakan JWT dari Privy.
    - **Session Delegation**: User melakukan tanda tangan (signature) **satu kali** di awal untuk meluncurkan "Trading Session".
    - Selama sesi aktif, transaksi dikirim tanpa popup tambahan (One-Click) menggunakan delegated session keys.
- **`admin_logs`**: `id`, `admin_id`, `action_type`, `target_id`, `description`, `timestamp`.
- **`ranks`**: `id`, `name` (Warrior/Epic/Mythic), `min_pnl_threshold`, `fee_multiplier`.
- **`leaderboards`**: `id`, `user_id`, `season_id`, `warrior_volume`, `strategist_pnl`, `support_staking_score`, `summoner_creator_score`, `wrs_total`.

### B. Arena & Token Management
Tabel untuk melacak setiap token yang lahir dan performanya.
- **`tokens`**: `id`, `address`, `creator_id`, `name`, `symbol`, `status` (Arena/Graduated/Graveyard), `trust_score`, `total_fees`.
- **`trades`**: `id`, `token_id`, `user_id`, `type` (Buy/Sell), `source` (ARENA/AMBIENT), `amount_monad`, `amount_token`, `fee_monad`, `tx_hash`, `timestamp`.
- **`candles` (OHLCV)**: `token_id`, `interval` (1m/5m/1h/1d), `open`, `high`, `low`, `close`, `volume`, `timestamp`.

### C. TimescaleDB Optimization
Untuk menangani jutaan baris data trade dan candle, tabel berikut dikonversi menjadi **Hypertables**:
- **`trades`**: Dipartisi berdasarkan kolom `timestamp`.
- **`candles`**: Dipartisi berdasarkan kolom `timestamp`. 
- **Unique Constraint**: Pada `candles`, constraint unik diletakkan pada `(token_id, interval, timestamp)`.

### D. AI Agent Context (Eliza OS Persistence)
- **`agent_logs`**: `id`, `agent_id`, `token_id`, `action_type`, `description`, `timestamp`.
- **`agent_memories`**: `id`, `agent_id`, `user_id`, `context_data` (JSONB).

---

## 3. High-Performance API (ElysiaJS)

ElysiaJS akan melayani permintaan dengan fokus pada *Type-Safety* dan *Speed* (Bun Runtime).

### A. Public Terminal Endpoints (B2C)
| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `GET` | `/v1/arena/tokens` | Mengambil list token aktif di Bonding Curve. |
| `GET` | `/v1/arena/stats/:address` | Data real-time chart dan trade history token. |
| `GET` | `/v1/leaderboard/current` | Daftar Top Trader musim ini. |
| `GET` | `/v1/user/:address` | Profil lengkap, Rank, dan PnL trader. |

### B. Infrastructure API (B2B SaaS)
Akses berbayar atau berbasis holding $AIVO untuk developer.
| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `GET` | `/v1/b2b/indexer/price` | Real-time price feed untuk semua token di Monad via aivo. |
| `POST` | `/v1/b2b/launchpad/deploy` | SDK endpoint untuk deploy token via platform eksternal. |

---

## 4. Real-time Stack (Redis & WebSockets)

Untuk mencapai pengalaman "ML-Style" (Mobile Legends) yang instan, update tidak menunggu polling database:
1. **Event Listener**: Indexer (RZUNA) mendeteksi trade di Monad.
2. **Redis Pub/Sub**: Indexer mengirimkan data trade ke Redis.
3. **Elysia WebSocket**: Backend langsung memancarkan data trade ke semua user yang sedang melihat token tersebut.
4. **UI Update**: Chart dan Leaderboard berubah secara instan tanpa refresh.

---

## 5. ERD Visual Overview

```mermaid
erDiagram
    USERS ||--o{ LEADERBOARDS : participates
    USERS ||--o{ TRADES : executes
    TOKENS ||--o{ TRADES : contains
    TOKENS ||--o{ CANDLES : aggregates
    TOKENS ||--o{ AGENT_LOGS : monitored_by
    SEASON ||--o{ LEADERBOARDS : tracks
    RANKS ||--o { USERS : defines
```

---

> [!IMPORTANT]
> **Data Security**: Meskipun kita tidak *anti-whale*, database akan melacak pola transaksi untuk membantu Agent **Rug Hunter** mendeteksi apakah creator mencoba melakukan *wash trading* untuk memanipulasi *Trust Score*.

---

> [!NOTE]
> **Next Document Priority**: *Tokenomics & Real Yield Distribution*. Kita akan merinci matematika pembagian dividen MON kepada pemegang $AIVO. Serta *UI/UX Design Concept* untuk Terminal.
