# 🔄 Trading Lifecycle: The Journey of an Order
**Version:** 1.0 (Apple-Standard/Premium)
**Focus:** Reliability & Ultra-Low Latency

---

## 1. Sequence of a "Buy" Order
Berikut adalah aliran data dari klik user hingga update grafik:

1. **Terminal (Frontend)**: User memasukkan jumlah MON $\to$ Frontend menghitung estimasi output via `BondingCurve` library lokal $\to$ User menekan 'Buy'.
2. **Security (Privy)**: Terminal menggunakan *Session Key* untuk memberikan tanda tangan transaksi secara otomatis (tanpa popup).
3. **Gateway (ElysiaJS)**:
   - Menerima signed transaction via `/trade/buy`.
   - Validasi skema Zod.
   - Forward transaksi ke **Premium RPC Monad**.
4. **Blockchain (Monad)**: `AivoArena.sol` mengeksekusi swap, mendistribusikan fee 1.2%, dan memancarkan event `Trade`.
5. **Indexer (RZUNA Go)**:
   - Menangkap event `Trade` dari blockchain dalam < 100ms.
   - Melakukan persistensi data ke PostgreSQL.
   - Publikasi update harga baru ke **Redis Pub/Sub**.
6. **Live Update**: Gateway (via WebSocket) menangkap publikasi Redis $\to$ Push data ke Terminal user. Terminal memperbarui candlestick secara instan.
7. **The 7-Day Deadlock**: Jika Token tidak lulus dalam 7 hari, perdagangan dihentikan dan likuidasi MON-Cash dimulai (50% Lock Refund untuk Kreator, Sisa MON Sita untuk Vault).

---

## 2. Container Separation (Microservices Context)
Layanan-layanan di atas berjalan dalam kontainer yang sepenuhnya terisolasi untuk menjamin keamanan dan skalabilitas:

| Container | Technology | Visibility | Responsibility |
| :--- | :--- | :--- | :--- |
| **`aivo-gateway`** | Bun / ElysiaJS | **Public** | API Gateway, WebSocket, Session Auth. |
| **`aivo-indexer`** | Go (Golang) | **Internal** | Real-time Blockchain Ingestion (RZUNA). |
| **`aivo-agent`** | Eliza OS (Node) | **Internal** | AI Analysis, Risk Scoring (Sentinel). |
| **`aivo-db`** | PostgreSQL 16 | **Private** | Historical Data, User Stats, Candles. |
| **`aivo-redis`** | Redis 7 | **Private** | Real-time Streaming, Cache, Pub/Sub. |

---

## 3. Error Handling & Failover
- **RPC Failure**: Gateway otomatis berpindah ke RPC cadangan jika provider utama timeout.
- **Indexer Lag**: Jika Indexer terlambat > 2 blok, Gateway akan memberikan peringatan "Lag Detected" dan beralih ke pembacaan saldo langsung dari RPC untuk menjaga akurasi eksekusi user.

---

> [!IMPORTANT]
> **Isolation Protocol**: Kontainer `aivo-indexer` dilarang keras menerima koneksi langsung dari internet. Seluruh data keluar-masuk wajib melewati `aivo-gateway` atau VPC internal.
