# 🛡️ Technical Specification: Smart Contracts & Bonding Curve
**Version:** 1.0 (Apple-Standard/Premium)
**Status:** Draft for Review

---

## 1. Executive Summary: The Stable Gaming Terminal
Architecture **aivo.sh** dirancang untuk menjadi protokol peluncuran token yang mengutamakan stabilitas dan keamanan. Berbeda dengan kompetitor yang liar, kita menggunakan model **Stable Linear** dengan **Virtual Monad** untuk memberikan "Bantalan" (Cushion) harga, memastikan bahwa pergerakan pasar—termasuk penjualan besar oleh pemain yang tamak—tidak menyebabkan kehancuran harga secara ekstrem.

Setiap token yang lahir memiliki jalur hidup yang diatur sepenuhnya oleh kode—mulai dari *Summoning* hingga *Graveyard*.

---

## 2. Smart Contract Architecture

Sistem ini terdiri dari tiga pilar kontrak yang saling berinteraksi secara otonom:

### A. AivoFactory.sol
Bertindak sebagai *entry point* dan pusat manajemen ekosistem.
- **Fungsi Utama**: Instansiasi token baru (ERC20), manajemen biaya pemuatan (Summoning Fee), dan registrasi metadata ke Indexer.
- **Token Metadata Strategy (IPFS)**:
  - Menggunakan skema JSON standar yang tersimpan di **IPFS**.
  - **Metadata Fields**: `name`, `symbol`, `description`, `image`, `banner`, `external_url` (Socials), dan `attributes` (Tags & Agent Intel).
  - `tokenURI` di smart contract merujuk langsung ke CID IPFS tersebut.
- **Honeypot-Proof Architecture**:
  - **Immutable Template**: Kreator hanya diizinkan memilih dari sekumpulan template token yang sudah diaudit. Kode tidak bisa diganti atau disisipi logika jahat pasca-deploy.
  - **Tax Guard**: Seluruh pajak (trading fee) dikelola oleh kontrak utama, bukan oleh fungsi custom di dalam token, sehingga "Honeypot Tax" mustahil dilakukan.
- **Proteksi Anti-Rugpull**: 
  - **Open for Whales & Snipers**: Tidak ada batasan `max_wallet` atau `max_transaction`. Kita menyambut volume tinggi dari whale dan sniper karena setiap langkah mereka mencetak **Trading Fee** yang signifikan.
  - **Dynamic Sniper Fee (The 60s Blitz)**: Untuk memaksimalkan pendapatan dari bot/sniper tercepat, trading fee ditetapkan sebesar **2.5% selama 60 detik pertama** setelah token rilis. Setelah itu, fee kembali ke tarif standar 1.2%.

### B. AivoArena.sol
Mesin ekonomi yang mengelola fase perdagangan awal (*Bonding Curve*).
- **Fungsi Utama**: Manajemen Swap (Buy/Sell), penghitungan harga real-time, dan pemantauan target likuiditas.
- **Logic Trading**: 
  - Menggunakan **Linear Bonding Curve** untuk stabilitas harga di fase awal.
  - Pajak 1.2% pada setiap transaksi (**0.7% Platform Revenue**, **0.5% Ecosystem Pool** [25/25/20/20/10]).

### C. AivoVault.sol
Penjaga likuiditas dan eksekutor strategi *Real Yield*.
- **Fungsi Utama**: Pengelolaan sisa likuiditas, otomatisasi penarikan LP (Graveyard), dan distribusi dividen MON kepada $AIVO stakers.
- **Mechanics**:
  - `reclaimArenaLiquidity()`: Dipicu jika token gagal mencapai target dalam 7 hari.
  - `migrateToAmbient()`: Mekanisasi migrasi 1,000,000 MON + Token ke Ambient Finance Singleton (`CrocSwapDex`) segera setelah target tercapai (Flash Graduation).
    - **Full Range Strategy**: Menjamin likuiditas dasar.
    - **Concentrated Depth**: Meningkatkan efisiensi modal di harga aktif.
  - `reclaimGraduateLiquidity()`: Dipicu jika volume di Ambient turun di bawah threshold selama 30 hari.

---

## 3. Mathematical Model: Linear Bonding Curve

Untuk memastikan keadilan dan mencegah manipulasi harga yang ekstrem (pump and dump), aivo.sh menggunakan model linear:

$$P = P_0 + m \cdot S$$

Dimana:
- **P**: Harga saat ini.
- **P0**: Harga awal (Starting Price).
- **m**: Kemiringan kurva (Slope).
- **S**: Supply yang telah beredar.

6. **AivoVault & Expansion Lock Mechanics**:
   Vault berfungsi sebagai brankas aset platform dengan protokol keamanan tinggi:
   1. **Managed LP**: LP dari token yang lulus dikunci permanen di Vault.
   2. **Expansion Assets**: Token $AIVO hasil buy-back dikunci selama **3-5 Tahun**.
   3. **Governance Unlock (Timelock)**: Dana ekspansi hanya dapat dibuka menggunakan Multi-sig Admin dengan **7 Hari Delay** (Timelock) untuk:
      - **DEX Migration**: Memindahkan likuiditas ke native AivoDEX.
      - **Ecosystem Fund**: Biaya pengembangan dan ekspansi operasional.
   4. **Transparency**: Seluruh status penguncian dan hitung mundur timelock dapat dipantau oleh publik di dashboard Admin.

---

## 4. Operational Workflows (Sequence)

```mermaid
sequenceDiagram
    participant Creator
    participant Factory as AivoFactory
    participant Arena as AivoArena
    participant Vault as AivoVault
    participant DEX as External DEX

    Creator->>Factory: summonToken(name, symbol) + 200 MON
    Factory->>Arena: deployArena(tokenAddress)
    Note over Arena: Fase Bonding Curve (7-Day Deadline)
    
    rect rgb(240, 240, 240)
        Note right of Arena: SUCCESS PATH (Ambient Graduation)
        Arena->>Vault: reachTarget(1M MON)
        Vault->>Ambient: poolInit(CrocSwapDex)
        Vault->>Ambient: addHybridLiquidity(Ambient + Concentrated)
    end

    rect rgb(255, 230, 230)
        Note right of Arena: FAILURE PATH (The Graveyard)
        Arena->>Vault: timeout(7d)
        Vault->>Vault: extractResidualMonad()
        Vault->>Vault: platformFee(20%)
        Vault->>Vault: ecosystemPool(80% -> 25/25/20/20/10)
    end
```

---

## 5. Rugpull-Resistance & Fee Parameters

| Parameter | Value (v1.0) | Description |
| :--- | :--- | :--- |
| **Trading Fee** | 1.2% / 2.5% | Pajak utama. **2.5% di 60 detik pertama**, kemudian normal 1.2%. |
| **MAX_GENESIS_BUY** | 5,000 MON | Batas maksimal pembelian awal kreator untuk mencegah monopoli. |
| **Genesis Lockup** | 50% Supply | 50% dari pembelian awal dikunci hingga Graduation. |
| **Summoning Fee** | 200 MON | Biaya masuk (100% Platform Revenue). |
| **Graduation Threshold**| 1,000,000 MON | Likuiditas target sebelum migrasi otomatis (Immediate). |
| **Graduation Tax** | 5,000 MON | Biaya migrasi ke DEX (100% Platform Revenue). |
| **Arena Duration** | 7 Days | Batas waktu perdagangan aktif di Bonding Curve. |
| **Liquidation (Fail)**| MON Cash Refund | Pengembalian modal kreator (75% position value) + Sita sisa MON Trader. |

---

> [!IMPORTANT]
> **Core Philosophy Update**: aivo.sh mengutamakan volume dan fee. Whale dan Sniper adalah kontributor utama fee yang memperkuat $AIVO. Fokus proteksi dialihkan total ke pencegahan penarikan likuiditas sepihak (Rugpull).
