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
    
    subgraph "Dual-Track Ingestion"
        Workers -->|Jalur A| Arena[Arena Parser]
        Workers -->|Jalur B| Ambient[Ambient Bridge Parser]
    end

    subgraph "Hot Path (Real-time)"
        Arena -->|Pub/Sub| Redis[(Redis)]
        Ambient -->|Pub/Sub| Redis
        Redis -->|WS Stream| Gateway[Elysia Hub]
        Gateway -->|One-Click| UI[Mobile Terminal]
    end
    
    subgraph "Cold Path (TimescaleDB Persistence)"
        Arena -->|GORM Bulk| DB[(PostgreSQL Trades)]
        Ambient -->|GORM Bulk| DB
        DB -->|Hypertable Hook| Candles[(PostgreSQL Candles)]
        Candles -->|Redis Hot-Cache| UI[Mobile Chart]
    end
```

---

## 3. Performance Guardrails (Anti-Drift)

### A. Non-Blocking Ingestion
- **Fetcher** bertugas hanya mengambil data mentah dan memasukkannya ke antrean internal. Jika database lambat, antrean akan tumbuh sementara (buffering) tanpa memperlambat pembacaan data blockchain terbaru.

### B. Bulk Persistency Strategy
- **Interval**: 500ms.
- **Threshold**: 200 Trades.
- **Method**: Menggunakan `INSERT ... ON CONFLICT` bulk via **GORM (Go)** untuk optimasi penulisan ke TimescaleDB.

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
| **`TOKEN_SUMMONED`** | Saat `AivoArena` meluncurkan token baru. | `address, creator, metadata, timestamp` |
| **`TRADE`** | Buy/Sell di Arena (Jalur A). | `token, user, is_buy, mon_amount, token_amount, timestamp` |
| **`AMBIENT_SWAP`** | Swap di Ambient Bridge (Jalur B). | `pool, user, is_buy, mon_amount, token_amount, timestamp` |
| **`GRADUATION`** | Saat target 1M MON tercapai. | `token_address, status` |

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
