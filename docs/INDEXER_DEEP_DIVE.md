# 🚀 Indexer Deep Dive: RZUNA Engine (Go)
**Version:** 1.0 (Apple-Standard/Premium)
**Status:** High-Performance Spec

---

## 1. Tech Stack: The Go Engine
Untuk menangani 10,000+ TPS dari Monad Network, RZUNA diimplementasikan menggunakan **Go (Golang)**. 
- **Concurrency**: Menggunakan Goroutines untuk parallel ingestion.
- **Memory Management**: Efisiensi bare-metal tanpa overhead runtime JS/TS.

---

## 2. RZUNA Architecture: The Go-to-Elysia Pipeline

```mermaid
graph TD
    Node[Monad Node] -->|gRPC Stream| Fetcher[Go Fetcher]
    Fetcher -->|Parallel Decode| Workers[Go Worker Pool]
    
    subgraph "Hot Path (Real-time)"
        Workers -->|Pub/Sub| Redis[(Redis)]
        Redis -->|WS Stream| Gateway[Elysia Hub]
        Gateway -->|One-Click| UI[Mobile Terminal]
    end
    
    subgraph "Cold Path (Persistence & Aggregation)"
        Workers -->|Message Queue| Stream[Redis Stream]
        Stream -->|Batch Handler| Persistor[Go Bulk Persistor]
        Persistor -->|Bulk Insert| DB[(Postgres Raw Trades)]
        DB -->|Continuous Aggregates| OHLCV[(Postgres Candles)]
        OHLCV -->|REST/gRPC| UI[Mobile Chart]
    end
```

---

## 3. Performance Guardrails (Anti-Drift)

### A. Non-Blocking Ingestion
- **Fetcher** bertugas hanya mengambil data mentah dan memasukkannya ke antrean internal. Jika database lambat, antrean akan tumbuh sementara (buffering) tanpa memperlambat pembacaan data blockchain terbaru.

### B. Bulk Persistency Strategy
- **Interval**: 500ms.
- **Threshold**: 200 Trades.
- **Method**: Menggunakan `COPY` command atau `INSERT ... ON CONFLICT` bulk via **Drizzle ORM** untuk optimasi penulisan.

### C. Stateless Scalability
- Service Indexer dirancang **Stateless**. Jika volume transaksi Monad melonjak, kita bisa me-spin up lebih banyak instance **Indexer Worker** untuk melakukan decoding event secara paralel.

---

## 4. Reorg & Consistency Logic
- **Block Buffer**: RZUNA menyimpan 100 block terakhir dalam status *unconfirmed* di Redis.
- **Finality Trigger**: Data baru dipindahkan ke PostgreSQL (Cold Path) hanya setelah mencapai ambang batas konfirmasi tertentu (misal: 10-20 blocks).
- **Hot-Self-Correction**: Jika node mendeteksi reorg, RZUNA akan melakukan `Ltrim` pada Redis cache dan meminta frontend me-refresh state lokal.

---

## 5. Monitoring KPI (Zero-Drift Metrics)
Kita memantau 3 metrik utama di **Grafana**:
1.  **Indexing Lag**: Selisih antara `Chain Head` dan `RZUNA Last Block` (Target: < 100ms).
2.  **Buffer Depth**: Jumlah transaksi di Redis Stream yang menunggu penulisan DB (Target: < 500).
3.  **Decoding Time**: Waktu yang dibutuhkan untuk memproses satu blok (Target: < 50ms).

---

> [!IMPORTANT]
> **No Direct Queries**: Terminal UI (Frontend) dilarang melakukan query histori trade langsung ke PostgreSQL saat sedang trading aktif. Semua data "Live" harus diambil dari **Redis Cache** atau **WebSocket Stream**.

---

## 6. RZUNA Event Payload Specification
Go Fetcher meng-ekstrak log dari node Monad dan mengubahnya menjadi format `internal_event` yang dioptimasi:

| Event Type | Logic Trigger | Key Data Fields |
| :--- | :--- | :--- |
| **`TOKEN_SUMMONED`** | Saat `AivoFactory` deploy token baru. | `address, creator, metadata_cid, timestamp` |
| **`SWAP_EX`** | Setiap kali terjadi Buy/Sell di Arena. | `user, is_buy, mon_amount, token_amount, price` |
| **`CURVE_SYNC`** | Status bonding curve saat ini. | `total_collateral, remaining_supply, progress_pct` |
| **`GRADUATION_START`**| Saat target 1M MON tercapai. | `token_address, ambient_pool_id, sqrt_price_init` |

---

## 7. WebSocket Live Pipeline (Indexer to Gateway)
Data mentah dari Redis Pub/Sub dikirim ke Gateway dalam format JSON "Lampu Merah" (Ultra-Fast):

```json
{
  "e": "TRADE",           // Event Type
  "E": 1672531200000,     // Event Time
  "s": "AIVO-TOKEN",      // Symbol
  "p": "0.00125",         // Price in MON
  "q": "10000",           // Quantity (Token)
  "v": "12.5",            // Value (MON)
  "m": true               // Is Buyer Maker? (Side detection)
}
```

---

> [!TIP]
> **Zero-Delay Delivery**: Indexer tidak menunggu konfirmasi blok untuk data "Live" di UI (Hot Path). Jika terjadi *reorg*, sistem akan mengirimkan pesan `EVENT_REVERT` untuk mengoreksi chart secara instan.

---

> [!NOTE]
> **Conclusion**: Dengan spesifikasi payload ini, aivo.sh menjamin waktu respons < 100ms dari *on-chain event* ke kedipan chart trader.
