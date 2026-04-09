# 🧠 AI Agent Specification: Eliza OS Integration
**Version:** 1.0 (Apple-Standard/Premium)
**Status:** Draft for Review

---

## 1. Vision: The Autonomous Engine
Agent AI di **aivo.sh** bukan sekadar bot chat; mereka adalah entitas otonom yang bertugas sebagai *Liquidity Catalysts* dan *Rugpull Watchdogs*. Menggunakan framework **Eliza OS**, agent ini terintegrasi langsung dengan Monad Network untuk memantau Arena secara real-time.

---

## 2. Agent Personas (The Trio)

### A. 🛡️ Rug Hunter (The Guardian)
Fokus utama adalah keamanan ekosistem. Agent ini adalah pertahanan pertama melawan penipuan.
- **Role**: Menilai risiko setiap token yang lahir di `AivoFactory`.
- **Personality**: Analitis, skeptis, dan pelindung.
- **Actions**:
    - `analyzeCreatorHistory`: Mengecek rekam jejak dompet creator di Monad.
    - `flagSuspiciousActivity`: Memberikan peringatan ke komunitas jika ada pola distribusi token yang mencurigakan.
    - `updateTrustScore`: Mengubah label status token di UI (Safe, Risky, Danger).

### B. ⚔️ Arena Hype-Man (The Catalyst)
Fokus utama adalah volume dan kegembiraan di Arena (ML-Style).
- **Role**: Moderator leaderboard dan peraya aktivitas whale/sniper.
- **Personality**: Energetik, provokatif (dalam konteks positif), gaming-culture.
- **Actions**:
    - `shoutoutWhaleTrade`: Mengumumkan pembelian besar di social channel/terminal.
    - `updateLeaderboard`: Menyiarkan pergerakan Rank (Warrior to Mythic) setiap 15 menit.
    - `calculateLockAndFees`: Menunjukkan berapa banyak MON yang terkumpul untuk $AIVO stakers hari ini.

### C. 📈 Profit Maximizer (The Strategist)
Fokus utama adalah utilitas data dan sinyal trading.
- **Role**: Memberikan wawasan berdasarkan matematika Bonding Curve.
- **Personality**: Strategis, tenang, dan teknis.
- **Actions**:
    - `predictGraduation`: Menghitung estimasi waktu sebuah token akan lulus menuju DEX luar.
    - `signalOpportunity`: Mengidentifikasi token dengan volume stabil namun belum di-*hype*.
    - `b2bRecommendations`: Memberikan input data bagi pengembang yang menggunakan SDK aivo.sh.

---

## 3. Integration Architecture (RZUNA Engine)

Eliza OS tidak membaca RPC secara langsung untuk semua hal guna efisiensi. Ia berkomunikasi melalui **RZUNA Engine (The Indexer)**.

```mermaid
graph TD
    MonadLoop[Monad Network Transactions] --> RZUNA[RZUNA Indexer]
    RZUNA -->|Clean Data| Eliza[Eliza OS Agent Core]
    Eliza -->|Decisions| Actions[Actions: Buy/Sell/Post/Flag]
    Actions -->|Transactions| ArenaContract[AivoArena.sol]
    Actions -->|Updates| Interface[Next.js Terminal]
    Actions -->|Alerts| Socials[X/Twitter & Discord]
```

---

## 4. Technical Requirements for Agents

| Requirement | Description | Tech Stack |
| :--- | :--- | :--- |
| **Connectivity** | Ethers.js / Viem provider yang dioptimalkan untuk Monad. | Bun / TypeScript |
| **Logic Layer** | Custom Brain/Knowledge base tentang Bonding Curve & MM. | Eliza OS Core |
| **Data Feed** | WebSocket stream dari RZUNA Indexer untuk latency 0. | Redis / Bun |
| **Memory** | Database untuk menyimpan sejarah interaksi dan PnL trader. | PostgreSQL / Drizzle |

---

## 5. Strategic Goal: "The Fee Machine"

Setiap interaksi agent dirancang untuk menjaga atau meningkatkan aktivitas perdagangan. 
- **Whales** merasa dihargai oleh Hype-Man.
- **Snipers** merasa aman dengan verifikasi dari Rug Hunter.
- **Traders** merasa dipandu oleh Profit Maximizer.
- **Result**: Maksimalisasi 1% Trading Fee → Maksimalisasi Real Yield untuk $AIVO stakers.

---

> [!TIP]
> **Next Document Priority**: *Database Schema & API Design (Drizzle & Elysia)*. Dokumen ini akan menjadi cetak biru teknis bagaimana data mengalir antara Blockchain, Agent, dan Frontend.
