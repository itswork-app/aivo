# 💎 Tokenomics & Real Yield Distribution ($AIVO)
**Version:** 1.0 (Apple-Standard/Premium)
**Status:** Draft for Review

---

## 1. The Core Philosophy
**"Every failure feeds the ecosystem."**
Tidak seperti platform launchpad tradisional yang rugi ketika token gagal, **aivo.sh** dirancang untuk tumbuh semakin kuat setiap kali ada token yang mati (*Graveyard*). Token **$AIVO** bukan sekadar token spekulasi, melainkan instrumen *Real Yield* yang menangkap nilai dari seluruh aktivitas ekonomi di Monad Network.

---

## 2. Supply Architecture

| Segment | Allocation | Vesting Schedule |
| :--- | :--- | :--- |
| **Community / Public** | 40% | Fair launch via AivoArena. |
| **Ecosystem & Rewards** | 30% | Dirilis secara bertahap untuk hadiah Ranked & Staking. |
| **Team & Advisors** | 15% | 12 bulan tebing, 24 bulan linear vesting. |
| **Treasury & B2B Fund** | 15% | Untuk pengembangan infrastruktur & liquidity support. |

**Total Supply:** 1,000,000,000 $AIVO (1 Billion)

---

## 3. Revenue Destinantion (The Flow of MON)

Setiap MON yang masuk ke platform melalui Trading Fee atau Graveyard dialokasikan sebagai berikut:

### A. Trading Fee (The Unified Engine)
- **Phase 1 (The 60s Blitz):** **2.5% fee** (100% Platform Revenue).
- **Phase 2 (Standard):** **1.2% total fee**.
    - **0.7% Platform Revenue (Treasury)**.
    - **0.5% Ecosystem Reward Pool** ($AIVO 25/25/20/20/10).

### B. Graveyard Extraction (The Sovereign Loop)
- **20% Platform Management Fee (Revenue)**.
- **80% Ecosystem $AIVO Reward Pool**: Dana dari Graveyard (MON) dan hasil penyitaan kedaulatan (50% dari Locked Creator tokens pada proyek gagal) digunakan untuk membeli $AIVO di market dan dibagikan dengan proporsi:
    - **90% Community Reward Pool**: Processed via 4 Pillars (25/25/25/25).
    - **10% Floor Guard Pool**: Split **50% Buyback / 50% LP Injection** (The "Sovereign Floor").

### C. Post-Graduation Revenue (The Managed LP)
Ketika token sudah lulus dan berada di DEX luar:
- **Graduation Tax**: Potongan **5,000 MON** dari pool likuiditas saat migrasi.
- **Protocol Fee (0.5%)**: Tetap ditarik dari setiap trade di platform aivo.sh.
    - **0.3% Platform Revenue**.
    - **0.2% Ecosystem Reward Pool** (25/25/20/20/10).
- **LP Reward Management**:
    - **20% Platform Management Fee** dari seluruh trading fee yang dihasilkan LP di DEX luar.
    - **80% Ecosystem Reward Pool**: Dibagikan sesuai model **25/25/20/20/10** (Warrior, Strategist, Support, Summoner, Floor Guard).

---

## 4. The Staking Engine (Real Yield)

Pemegang $AIVO yang melakukan staking tidak mendapatkan "token baru" (Inflasi), melainkan mendapatkan **hadiah $AIVO yang dibeli balik (Buyback) oleh platform dari pasar menggunakan MONAD murni**.

- **Mechanism**: Platform Revenue (MON) -> Market Buyback -> $AIVO Reward Distribution.
- **The Flywheel**: Semakin tinggi volume perdagangan, semakin besar tekanan beli (*buying pressure*) terhadap $AIVO di market.
- **Claim Frequency**: Real-time accrual, dapat diklaim dalam bentuk $AIVO.

### 6. The Sovereign Distribution Model (V2.5)
**Arus Dana Masuk**: Trading Fees (Arena), Graveyard (Liquidations), and LP Fees (Ambient).
Dana Ekosistem diproses melalui **Three-Layer Choice Engine** di Vault:

1. **Layer 1: Source (Arena)**: Platform Fee **70 BPS** (Untouchable).
2. **Layer 2: Primary (Vault)**: 90% Reward Pool / 10% Floor Guard Pool.
3. **Layer 3: Pillars**:
    - **The Warriors (25%)**: Personal Level progres (Volume).
    - **The Strategists (25%)**: Competitive **Ranked** Arena (PnL).
    - **The Support (25%)**: Staking-based weight.
    - **The Summoners (25%)**: Creator Trust Score weight.
    - **The Floor Guard**: 50% Buyback / 50% LP.

### 5.1 Level vs Reward Multiplier
Your level determines your share in the Warrior, Support, and Summoner pools:

| Level Tier | Name | Reward Multiplier |
| :--- | :--- | :--- |
| **1 - 9** | Peasant | 0x (No Reward) |
| **10 - 29** | Merchant | 1x |
| **30 - 59** | Warrior/Knight | 3x |
| **60 - 89** | Sovereign | 10x |
| **90 - 100** | God-Mode | 25x |

---

## 5. Staking Utility Tiers (Gaming Synergy)
Staking $AIVO memberikan keuntungan lebih dari sekadar dividen MON (Real Yield):

| Tier | Required $AIVO Staked | Utility Perks |
| :--- | :--- | :--- |
| **Pioneer** | 100,000 | Akses ke Agent **Rug Hunter** (Trust Score Basic). |
| **Sentinel** | 500,000 | Akses ke Agent **Profit Maximizer** (Advanced Signals). |
| **Legend** | 2,500,000 | Discount 25% pada Trading Fee + Early access token baru. |
| **Oracle** | 10,000,000 | Akses ke "Private God-Path" (Indexer data latensi rendah). |

---

## 6. B2B Sink & Strategic Expansion Lock
Pendapatan dari layanan B2B (API SaaS & SDK) digunakan untuk membangun cadangan aset platform:
1. **Mandatory Holding**: Setiap partner B2B wajib melakukan staking minimal **5,000,000 $AIVO**.
2. **Buy-back & Strategic Lock**: 50% dari B2B revenue digunakan untuk membeli $AIVO di market dan dikirim ke **AivoVault** sebagai **Expansion Assets**.
3. **Lock Period & Purpose**: Aset ini dikunci selama minimal **3-5 Tahun**. Dana ini dapat dibuka melalui mekanisme tata kelola (Multi-sig) hanya untuk tujuan:
    - **Ekspansi Ekosistem**: Pendanaan pengembangan modul baru.
    - **DEX Migration**: Memindahkan likuiditas ke DEX mandiri Aivo di masa depan.
    - **RWA Bridge**: Menjadi instrumen jaminan (collateral) untuk pendanaan aset fisik (Gedung & Hotel) di jaringan properti Aivo.

---

## 7. Visual Ecosystem Loop

```mermaid
graph LR
    Sub[B2B Customers] -->|API Fees| BuyBack[Buy-back & Lock]
    RWA[Physical Merchants] -->|AivoPay Fees| Vault[AivoVault]
    TokenDeath[Token Fails] -->|Graveyard Monad| Vault
    Vault -->|20% Platform Fee| Platform[Platform Revenue]
    Vault -->|80% Ecosystem Pool| EcosystemPool[Ecosystem Reward Pool]
    EcosystemPool -->|Buy-back $AIVO from Market| AivoRewards[$AIVO Payouts]
    
    AivoRewards -->|Recirculation| Stakers[$AIVO Stakers]
    AivoRewards -->|Massive Buying Pressure| Price[$AIVO Price Floor]
    AivoRewards -->|Rewards| Traders[Top Traders]
    AivoRewards -->|Rewards| Creators[Top Creators]
    Platform -->|Profit| Founder[The House/Owner]
    BuyBack -->|Seeds Future DEX| Vault
```

---

> [!IMPORTANT]
> **The Rising Floor**: Karena setiap "kegagalan" token menyumbangkan 25% MON-nya ke Liquidity Pool $AIVO, likuiditas token platform kita akan terus menebal secara organik seiring waktu. Ini menciptakan "Price Floor" yang terus naik secara fundamental.

---

> [!NOTE]
> **Next Document Priority**: *UI/UX Design Concept - The Aivo Terminal (ML-Style)* atau *Go-to-Market Strategy (Season 1)*.
