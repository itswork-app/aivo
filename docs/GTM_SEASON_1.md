# 🚀 Go-To-Market (GTM) & Season 1 Mechanics
**Version:** 1.0 (Apple-Standard/Premium)
**Status:** Draft for Review

---

## 1. Season 1: "The Awakening of Monad"
Siklus pertama aivo.sh dirancang untuk menciptakan momentum awal yang masif di jaringan Monad. Satu musim berlangsung selama **30 Hari**, ditutup dengan pembagian hadiah besar bagi para top trader.

---

## 2. The 5 Pillars of Progression
Pemain berkompetisi dalam lintasan karir yang berbeda, masing-masing dengan alokasi hadiahnya sendiri:

1. **The Warriors (25% Pool)**: Berdasarkan **Trading Volume**.
2. **The Strategists (25% Pool)**: Berdasarkan **Net PnL**.
3. **The Support (20% Pool)**: Berdasarkan **$AIVO Staking Loyalty**.
4. **The Summoners (20% Pool)**: Berdasarkan **Creator Success Score**.
5. **The Floor Guard (10% Pool)**: **Auto-LP Re-injection**.

| Rank | Stars Required | Reward Multiplier | Visual Badge |
| :--- | :--- | :--- | :--- |
| **Warrior** | 3 Stars | 1x | Bronze Shield |
| **Elite** | 3 Stars | 1.2x | Silver Sword |
| **Master** | 4 Stars | 1.5x | Golden Helm |
| **Grandmaster**| 5 Stars | 1.8x | Medallion |
| **Epic** | 5 Stars | 2.2x | Purple Gem |
| **Legend** | 5 Stars | 2.5x | Dragon Scale |
| **Mythic** | Grading (Points) | 3x + Real Yield | Eternal Monad |

**How to earn Stars:**
- **+1 Star**: Setiap tercapai profit bersih 1,000 MON.
- **-1 Star**: Jika rugi bersih melebihi 1,000 MON.
- **Mythic Grading**: Setelah mencapai Mythic, sistem berubah menjadi **Mythic Points** (0 - 999+).
    - *Mythic Honor*: 250 Points.
    - *Mythic Glory*: 500 Points.
    - *Mythic Immortal*: 1000+ Points.

---

## 3. XP & Level System (Anti-Wash Trading)
Level pemain (1 - 100) menentukan akses ke fitur eksklusif dan multiplier hadiah. Untuk mencegah manipulasi Level melalui *wash trading*, XP hanya diberikan dengan aturan ketat:

- **Minimum Trade Volume for XP**: Transaksi di bawah **1,000 MON** ($\approx$ $30) tidak memberikan XP sama sekali.
- **XP Calculation**: 
    - Setiap trade di atas 1,000 MON memberikan XP dasar.
    - Bonus XP diberikan berdasarkan volume (misal: 1 XP per 10,000 MON volume).
- **Anti-Spam**: Transaksi pada token yang sama secara bolak-balik dalam waktu singkat (< 1 menit) akan mengalami *diminishing results* pada perolehan XP.

---

## 4. Ranked Protection & Bonus (The ML Logic)
Untuk menjaga retensi trader, kita menerapkan sistem poin tambahan:

- **Aivo Protection Points**: Setiap trading fee yang dibayarkan dikonversi menjadi poin perlindungan. Jika poin penuh, satu kali "kekalahan" (Loss) tidak akan mengurangi Bintang.
- **Win Streak Bonus**: Profit berturut-turut pada 3 token berbeda memberikan ekstra Bintang.
- **Daily Mission**: Bonus XP/Points untuk aktivitas pertama setiap hari (First Trade of the Day).

---

## 3. Prize Pool Allocation
Hadiah berasal dari **Arena Trading Fee** (0.5% Jatah Pool) dan **Graveyard Extractions** (30% Jatah Pool).

- **25% The Warriors Pool ($AIVO)**: Dibagikan kepada Top Volume Traders.
- **25% The Strategists Pool ($AIVO)**: Dibagikan kepada Top PnL Traders.
- **20% The Support Pool ($AIVO)**: Dibagikan kepada Staker setia pemegang $AIVO.
- **20% The Summoners Pool ($AIVO)**: Dibagikan kepada Top Token Creators.
- **10% The Floor Guard Pool**: Digunakan untuk intervensi harga dan likuiditas protokol.

### Standardized Weighted Reward Score (WRS)
Setiap pilar memiliki multiplier XP dan Rank sendiri:
`WRS_User = Metrics_Pilar * MultiplierRank * MultiplierLevel`

- **PnL (70%)**: Fokus pada hasil nyata.
- **Volume (30%)**: Fokus pada kontribusi likuiditas.
- **Multiplier Level**: Memberikan keuntungan 1% tambahan per Level akun.

---

## 4. Launch Phases: "The Shovel Rollout"

### Phase 1: Genesis Summoning (Week 1)
- Peluncuran token **$AIVO** melalui Arena sendiri.
- Staking $AIVO diaktifkan segera untuk mulai menangkap yield dari token-token berikutnya.

### Phase 2: The Arena Opening (Week 2)
- Akses penuh untuk pembuatan token bagi "Verified Creators".
- Aktivasi Agent **Rug Hunter** untuk memberikan Trust Score awal.

### Phase 3: B2B Expansion (Week 3-4)
- Pembukaan akses API/SDK bagi partner strategis.
- Integrasi dengan delegator/validator Monad untuk eksposur ekosistem.

---

## 5. Viral Growth Mechanics (The Referral Quest)

- **Invite & Earn**: User mendapatkan 5% dari trading fee yang dihasilkan oleh orang yang mereka ajak.
- **Rug Reward**: Hadiah khusus bagi user yang berhasil "melaporkan" potensi rugpull melalui Agent **Rug Hunter** sebelum korban bertambah.

---

## 6. Season Reset Mechanics (The ML-Style Fresh Start)
Pada akhir periode 30 hari, transisi ke musim baru dilakukan untuk menyegarkan kompetisi dan memberikan penghargaan bagi pejuang setia.

### A. Ranked Soft-Reset (Derank Mapping)
Seluruh pemain akan diturunkan peringkatnya untuk memulai pendakian baru. Poin Perlindungan akan dihanguskan.

| Rank Musim Sebelumnya | Rank Awal Musim Baru |
| :--- | :--- |
| **Mythic Immortal (1000+)** | **Epic I** |
| **Mythic Glory (500+)** | **Epic II** |
| **Mythic Honor (250+)** | **Epic III** |
| **Mythic (0 - 249)** | **Epic IV** |
| **Legend I - V** | **Epic V** |
| **Epic I - V** | **Grandmaster I** |
| **Grandmaster I - V**| **Master I** |
| **Warrior / Elite** | **Warrior III** (Fresh Start) |

### B. Seasonal Rewards (The Victory Loot)
Hadiah tidak diberikan berdasarkan rank saat reset, melainkan berdasarkan **Highest Rank (Rank Tertinggi)** yang pernah dicapai selama musim tersebut:
- **Exclusive Terminal Skin**: Skin antarmuka terbatas untuk Rank **Master** ke atas.
- **Victory Badge**: Medali permanen di profil user yang menunjukkan pencapaian mereka (misal: "S1 Mythic Immortal").
- **Season Ecosystem Pool**: Distribusi $AIVO langsung ke wallet berdasarkan proporsi kontribusi dalam pilar (Warriors, Strategists, Support, Summoners).

### C. Level Persistence & Archive
- **User Level (XP)**: **TIDAK DIRESET**. Ini adalah prestise jangka panjang.
- **Season Stats Archive**: Data PnL, Win-rate, dan Most Traded Token musim lalu akan dipindahkan ke tab "Archives" untuk bukti sejarah.

---

## 7. Anti-Wash Trading (Cheat Protection)
Sistem peringkat menggunakan **Net PnL setelah pajak**. 
- Karena setiap trade dikenakan pajak 1.2% (atau 2.5% di awal), pelaku *wash trading* (jual-beli ke diri sendiri) akan terus kehilangan MON secara konstan tanpa menaikkan peringkat mereka secara efektif.

---

> [!TIP]
> **Community First**: Kita akan mengincar "Alpha Community" di Monad Network melalui whitelist khusus bagi pemegang token ekosistem Monad lainnya untuk bergabung di Season 1.

---

> [!NOTE]
> **Next Document Priority**: *B2B Infrastructure: The "Launchpad-in-a-box" SDK*. Kita akan merinci apa yang dijual aivo.sh kepada developer lain.
