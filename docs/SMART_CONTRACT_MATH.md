# 📐 Smart Contract Mathematics & Economic Logic
**Version:** 1.0 (Apple-Standard/Premium)
**Status:** Draft for Review

---

## 1. Linear Bonding Curve with Virtual Liquidity
Aivo.sh menggunakan mekanisme **Virtual Monad** untuk menentukan harga awal tanpa memerlukan likuiditas riil di awal. Ini mencegah "zero-price" pada transaksi pertama dan menetapkan valuasi awal token.

Konsep:
- **$V_{MON}$ (Virtual Monad)**: Likuiditas bayangan yang ditambahkan ke perhitungan harga.
- **$S_{Virtual}$**: Supply bayangan yang sudah dianggap "beredar".

Harga unit $P$ pada supply riil $S$ saat ini didefinisikan sebagai:
$$P(S) = m \cdot (S + S_{Virtual}) + P_0$$

Atau dalam model Constant Product (jika menggunakan XY=K):
$$P(S) = \frac{k}{(V_{MON} + MON_{Collected})^2}$$

*Catatan: Kita akan menggunakan model Linear yang disesuaikan dengan Virtual Offset untuk konsistensi gaming.*

---

## 2. Standard Constants (The Baseline & Cushion Logic)
Untuk menjaga stabilitas ekonomi dan memberikan **"Bantalan" (Cushion)** bagi trader retail agar harga tidak jatuh secara ekstrim saat terjadi aksi jual besar:

- **$V_{MON}$ (Virtual Monad)**: `50,000 MON` (Bertindak sebagai likuiditas awal/bantalan).
- **Rationale**: Likuiditas virtual ini memastikan kurva harga tidak dimulai dari nol, sehingga memberikan *depth* yang cukup bagi transaksi awal dan menstabilkan volatilitas.
- **$Target_{Graduation}$**: `1,000,000 MON` (riil).
- **Initial Supply**: `1,000,000,000` (1 Miliar Token).
- **Graduation Threshold**: Fase Bonding Curve berakhir ketika **100%** dari supply yang tersedia terjual, yang akan menghasilkan akumulasi **1,000,000 MON** riil di dalam kontrak (setelah dikurangi fee).

---

## 3. Integral Price Calculation (The Buy/Sell Math)
Untuk membeli sejumlah $\Delta S$ token, biaya total dalam MON ($C$) bukan sekadar $P \times \Delta S$, melainkan luas area di bawah kurva dari supply awal $S_1$ ke supply akhir $S_2$:

$$C = \int_{S_1}^{S_2} (m \cdot S + P_0) \, dS$$
$$C = \left[ \frac{1}{2} m S^2 + P_0 S \right]_{S_1}^{S_2}$$
$$C = \left( \frac{1}{2} m S_2^2 + P_0 S_2 \right) - \left( \frac{1}{2} m S_1^2 + P_0 S_1 \right)$$

Logika ini diterapkan di dalam `AivoArena.sol` menggunakan skala **18 desimal** (Fixed Point Math) untuk mencegah *precision loss*.

---

## 3. Fee Allocation Logic (Precision Distribution)
Setiap transaksi dikenakan pajak yang dipotong langsung dari nilai MON yang masuk.

### A. Phase 1: The 60s Blitz (2.5% Fee)
Jika `block.timestamp <= launchTime + 60s`:
- $Fee_{Total} = C \times 0.025$
- **$Treasury_{Platform}$** = $C \times 0.025$ (100% Revenue Sniper Zone)

### B. Phase 2: Standard (1.2% Fee)
Jika `block.timestamp > launchTime + 60s`:
- $Fee_{Total} = C \times 0.012$
- **$Treasury_{Platform}$** = $C \times 0.007$ (Premium House Revenue)
- **$Ecosystem_{Pool}$** = $C \times 0.005$ (Socialized Rewards: 25/25/20/20/10)

---

## 3.5. Genesis Buy Dynamics (The Commitment Protocol)
Untuk memastikan kreator memiliki *skin in the game* dan mencegah manipulasi harga awal:
- **Mandatory Genesis Buy**: Kreator wajib melakukan pembelian awal.
- **50% Genesis Lock**: 50% dari token pembelian awal dikunci di kontrak `AivoArena`.
- **Skenario Lulus (Graduation)**: 100% token yang terkunci dilepaskan sepenuhnya ke Kreator saat migrasi ke DEX.
- **Skenario Gagal (Graveyard/Partial Seizure)**: 
    - **50% dari Locked**: Dikembalikan ke Kreator (*Soft Landing*).
    - **50% sisanya dari Locked**: Disita oleh protokol dan dibagi sesuai hukum **Sovereign Loop**:
        - **20% Platform Treasury**.
        - **80% Ecosystem Reward Pool**.

---

## 4. Graduation & Ambient Migration Math
Token dianggap lulus jika total MON yang terkumpul di dalam kontrak (setelah dikurangi fee) mencapai target:
$$MON_{Pool} \ge 1,000,000 \, \text{MON}$$

### A. Ambient Price Initialization
Ambient menggunakan arsitektur $\sqrt{P}$ (Square Root Price) untuk efisiensi gas. Harga awal di Ambient ($P_{Init}$) disinkronkan dengan harga akhir di Arena ($P_{Final}$):
$$\sqrt{P}_{Init} = \sqrt{P_{Final}}$$

### B. Hybrid Liquidity Allocation
Saat migrasi via `AivoVault`, likuiditas dibagi dua komponen:
1. **Ambient Liquidity (Full Range)**: Memberikan dukungan harga dari nol hingga tak terhingga.
2. **Concentrated Liquidity (Price Band)**: Dialokasikan pada kisaran $[\text{Tick}_{Current} \times 0.9, \text{Tick}_{Current} \times 1.1]$ untuk memperdalam likuiditas pasca-migrasi.

---

## 5. Graveyard Extraction Model (The Sovereign Loop)
Jika token gagal mencapai target dalam 24 jam, sisa MON dialokasikan:
- **Platform Management Fee**: 20% (Treasury Platform).
- **Ecosystem Reward Pool**: 80% (Dibagikan 25/25/20/20/10 dalam bentuk $AIVO).

---

## 6. Security Math: Slippage Protection
User dapat menentukan `minAmountOut` untuk menghindari *frontrunning*.
$$Amount_{Expected} = f(C)$$
$$Amount_{Min} = Amount_{Expected} \times (1 - \text{Slippage Tolerance})$$

Jika $Amount_{Actual} < Amount_{Min}$, transaksi akan di-revert secara atomik.

---

> [!IMPORTANT]
> **Rounding Policy**: Selalu lakukan pembulatan ke bawah (*Round Down*) pada perhitungan output token untuk user, dan pembulatan ke atas (*Round Up*) pada perhitungan input MON dari user. Ini menjamin keamanan kas platform (Platform Solvency).

---

> [!NOTE]
> **Next Step**: Apakah rincian matematika ini sudah cukup transparan, atau kita perlu mendefinisikan angka spesifik untuk **m (Slope)** dan **Initial Price**?
