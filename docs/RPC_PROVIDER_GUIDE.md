# 🌐 Monad RPC & WSS Provider Guide
**Version:** 1.0 (Apple-Standard/Premium)
**Focus:** High-Throughput & Low-Latency Connectivity

---

## 1. RPC Comparison Matrix

| Provider | Type | Model | Best For | WSS Performance |
| :--- | :--- | :--- | :--- | :--- |
| **Chainstack** | Enterprise | Request-based / Sub | Indexer (RZUNA) | ⭐⭐⭐⭐ (Very Stable) |
| **QuickNode** | Managed | Sub / Add-on | Terminal UI (Real-time) | ⭐⭐⭐⭐⭐ (Fastest WSS) |
| **Ankr** | Decentralized | Pay-as-you-go / Free | Public Gateway | ⭐⭐⭐ (Good Coverage) |
| **Alchemy** | Dev Platform | Compute Units (CUs) | Dev Tools & Debugging | ⭐⭐⭐⭐ (Rich Tools) |
| **dRPC** | Aggregator | Pay-as-you-go | Cost-Efficient Scaling | ⭐⭐⭐ (Great Price) |

---

## 2. Pricing Breakdown

### A. Free Tier (Development Phase)
- **Ankr Public**: Tanpa API key, cocok untuk tes koneksi dasar.
- **Chainstack Developer**: Memberikan kuota request bulanan yang cukup besar untuk internal testing.

### B. Pay-As-You-Go (Early Production)
- **dRPC**: Anda hanya membayar apa yang Anda gunakan. Bagus untuk fase peluncuran di mana volume transaksi belum stabil.
- **Blast (Bware)**: Infrastruktur terdesentralisasi dengan model PAYG yang sangat kompetitif.

### C. Subscription / Dedicated (Scale Phase)
- **QuickNode (Pro)**: Memberikan akses ke "Acceleration" dan global routing. Wajib jika kita ingin mengejar 10k TPS.
- **Chainstack Dedicated**: Anda mendapatkan satu server node Monad khusus untuk Aivo. Pilihan terbaik untuk keamanan dan stabilitas maksimal.

---

## 3. Aivo.sh Integration Strategy (The Hybrid Approach)

Untuk memaksimalkan performa dan meminimalkan biaya, kita akan menggunakan strategi **Multi-RPC**:

1.  **Primary Indexer RPC**: **QuickNode** (WSS Dedicated) untuk memastikan RZUNA Indexer mendapatkan data block terbaru tanpa delay.
2.  **Fallback RPC**: **Ankr/dRPC** (PAYG) yang akan otomatis digunakan jika provider utama mengalami gangguan.
3.  **Local Dev**: Menggunakan **Ankr Public** atau node lokal Foundry untuk testing harian.

---

## 4. Hardware Self-Hosting (The "God" Tier)
Jika volume harian sudah mencapai jutaan MON, opsi paling murah dan cepat adalah **Self-Hosting Monad Full Node** di server Bare Metal (misal: Hetzner atau AWS). Ini memberikan latensi nol antara Node dan Indexer.

---

> [!IMPORTANT]
> **WSS Limits**: Selalu periksa batas "Concurrent WebSocket Connections" pada paket yang Anda pilih. Terminal Aivo membutuhkan koneksi WSS tetap untuk setiap user yang sedang aktif melihat chart.

---

> [!NOTE]
> **Conclusion**: Mulailah dengan **Chainstack Developer** (Gratis), kemudian migrasi ke **QuickNode PAYG** saat testing beta, dan akhirnya ke **Dedicated Node** saat peluncuran Season 1.
