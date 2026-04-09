# Arsitektur Dua Jalur — Indexer & Trading Engine

> Dokumen ini menjelaskan bagaimana Aivo menangani dua sumber data perdagangan:
> **Arena** (bonding curve internal) dan **Ambient** (DEX publik pasca-graduasi).

---

## 1. Arsitektur Dua Jalur (Go Indexer)

Indexer menjalankan **dua goroutine** paralel dalam satu aplikasi Go:

### Jalur A — Internal Arena
| Aspek | Detail |
|-------|--------|
| **Fokus** | Kontrak `AivoArena.sol` |
| **Tugas** | Rekam setiap swap untuk hitung Rank, XP, dan PnL |
| **Status** | Data **primer** untuk kompetisi bulanan |
| **Event** | `Trade(token, user, isBuy, monAmount, tokenAmount, timestamp)` |

### Jalur B — Ambient Bridge
| Aspek | Detail |
|-------|--------|
| **Fokus** | Kontrak Ambient (Singleton) |
| **Tugas** | Filter event swap yang berhubungan dengan token aivo.sh yang sudah **lulus** + token luar yang populer |
| **Status** | Data **sekunder** untuk likuiditas market luas |
| **Event** | Ambient `Swap(...)` — difilter per `poolIdx` yang relevan |

### Diagram Alur

```
┌──────────────────────────────────────────────────┐
│                  Monad Testnet                    │
│  ┌──────────────┐        ┌──────────────────┐    │
│  │ AivoArena.sol│        │ Ambient Singleton│    │
│  └──────┬───────┘        └────────┬─────────┘    │
└─────────┼────────────────────────┼───────────────┘
          │                        │
    ┌─────▼─────┐           ┌──────▼──────┐
    │ Jalur A   │           │  Jalur B    │
    │ Arena     │           │  Ambient    │
    │ Goroutine │           │  Goroutine  │
    └─────┬─────┘           └──────┬──────┘
          │   source="ARENA"       │  source="AMBIENT"
          └──────────┬─────────────┘
                     ▼
          ┌──────────────────┐
          │  PostgreSQL +    │
          │  TimescaleDB     │
          │  (trades table)  │
          └────────┬─────────┘
                   ▼
          ┌──────────────────┐
          │ Elysia Gateway   │
          │ Unified Candle   │
          │ API              │
          └──────────────────┘
```

---

## 2. Cara Eksekusi Trading (The "Mean" Interface)

### Smart Routing

| Status Token | Target Kontrak | Fungsi |
|-------------|----------------|--------|
| `Active` (di Arena) | `AivoArena.sol` | `buy()` / `sell()` |
| `Graduated` (di Ambient) | Ambient Singleton | `swap()` |

**Frontend (Next.js)**: Cek status token via API → jika `Active`, kirim tx ke Arena. Jika `Graduated`, kirim tx ke Ambient.

**Backend (Elysia)**: Menyajikan data candle (OHLCV) yang sudah **digabung** dari kedua jalur ke satu endpoint:
```
GET /api/v1/candles?token=0x...&interval=1m
```

Database tidak peduli sumbernya — query menyajikan grafik mulus dari kedua sumber.

---

## 3. Keuntungan Cuan & Operasional

### Revenue Streams dari Ambient Integration

| Sumber | Model | Estimasi |
|--------|-------|----------|
| **Convenience Fee** | 0.1% tambahan saat user trading token Ambient lewat terminal aivo.sh | Per-swap |
| **$AIVO Buyback** | Sebagian fee Ambient otomatis digunakan untuk membeli dan **burn/stake** $AIVO | Otomatis |
| **Retention** | User tidak pergi — dari "Lahir" (Arena) sampai "Raksasa" (Ambient), semua di aivo.sh | Long-term |

---

## 4. Normalisasi Data (GORM + TimescaleDB)

### Model Trade (Unified)

```go
type Trade struct {
    Timestamp   time.Time `gorm:"not null;index"`
    TokenAddr   string    `gorm:"type:varchar(42);index;not null"`
    Source      string    `gorm:"type:varchar(10);not null"` // "ARENA" atau "AMBIENT"
    UserAddr    string    `gorm:"type:varchar(42);not null"`
    Type        string    `gorm:"type:varchar(4);not null"`  // "Buy" atau "Sell"
    Price       string    `gorm:"type:numeric;not null"`
    AmountMonad string    `gorm:"type:numeric;not null"`
    AmountToken string    `gorm:"type:numeric;not null"`
    FeeMonad    string    `gorm:"type:numeric;not null"`
    TxHash      string    `gorm:"type:varchar(66);uniqueIndex;not null"`
}
```

### Query Candle (Unified)
```sql
-- TimescaleDB continuous aggregate (contoh)
SELECT
    time_bucket('1 minute', timestamp) AS bucket,
    token_addr,
    first(price, timestamp)  AS open,
    max(price)               AS high,
    min(price)               AS low,
    last(price, timestamp)   AS close,
    sum(amount_monad)        AS volume
FROM trades
WHERE token_addr = '0x...'
GROUP BY bucket, token_addr
ORDER BY bucket DESC;
```

Database tidak peduli sumber dari `ARENA` atau `AMBIENT` — query menyajikan grafik tunggal yang mulus.

---

## 5. Implementasi di Indexer

### main.go (Dual Goroutine)
```go
func main() {
    // ... setup ...

    // Jalur A: Arena
    arenaParser, _ := parser.NewArenaParser(client, arenaAddr, store, redis)
    arenaListener, _ := listener.NewBlockListener(client, rpcURL, 2, redis, store, arenaParser)

    // Jalur B: Ambient
    ambientParser, _ := parser.NewAmbientParser(client, ambientAddr, store, redis)
    ambientListener, _ := listener.NewBlockListener(client, rpcURL, 2, redis, store, ambientParser)

    // Run parallel
    go arenaListener.Start(ctx)   // Goroutine A
    go ambientListener.Start(ctx) // Goroutine B

    <-ctx.Done()
}
```

### Status Flow
```
Token Lahir (summon) → Arena Active → Graduation Threshold →
→ Graduated → Ambient LP Created → Ambient Trading Active
```

---

## 6. Fase Implementasi

| Fase | Scope | Status |
|------|-------|--------|
| **3.2** | Arena Indexer + TimescaleDB + Metadata | ✅ Done |
| **3.3** | Deploy ke Monad Testnet | 🔜 Next |
| **3.4** | Ambient Parser + Dual Goroutine | 📋 Planned |
| **3.5** | Smart Routing Frontend + Unified Candle API | 📋 Planned |
| **3.6** | Penyelarasan "The Mean Rule" (Adjustable Parameters) | 🔨 In Progress |

---

## 8. Profil Lingkungan (Dual-Mode Deployment)

Untuk efisiensi pengembangan dan keandalan produksi, Aivo menggunakan skrip deploy otomatis yang membedakan parameter berdasarkan `block.chainid`:

### A. Arena Latihan (Monad Testnet - 10143)
Mode ini dioptimalkan untuk pengujian integrasi cepat dan sinkronisasi Indexer.
- **Summon Fee**: 1 MON.
- **Graduation Threshold**: 10 MON (Instant Graduation).
- **Graduation Tax**: 1 MON.
- **Bounty**: 1 MON.

### B. Arena Sovereign (Mainnet / Default)
Mode rill untuk operasional publik dengan parameter ekonomi matang sesuai V2.1.
- **Summon Fee**: 20 MON.
- **Graduation Threshold**: 100.000 MON.
- **Graduation Tax**: 1.000 MON.
- **Bounty**: 500 MON.

---

## 9. Kebijakan "The Mean Rule" (Sovereign Efficiency)

Untuk menjaga keberlangsungan platform dan kepercayaan pengguna, Aivo menerapkan kebijakan parameter ekonomi dinamis yang terproteksi:

### A. Parameter yang Dapat Disesuaikan (Adjustable)
Parameter berikut dapat diubah oleh Owner tanpa re-deploy kontrak:
- **Summoning Fee**: Biaya pembuatan token ($MON). Default: 20 MON.
- **Trading Fee**: Potongan setiap swap (BPS). Blitz: 2,5% (60s), Standard: 1,2%.
- **Graduation Threshold**: Target likuiditas sebelum pindah ke Ambient (100.000 MON).
- **Graduation Tax**: Potongan migrasi satu arah ke Platform Treasury (1.000 MON).
- **Liquidation Split**: Pembagian MON saat token gagal (Creator vs Platform). Default: 20% Platform.
- **Virtual Monad BPS**: Ketebalan bantalan likuiditas di kurva harga (% dari Threshold).
- **Graduation Bounty**: Hadiah bagi user yang memicu kelulusan token (Hunter Reward).

### B. Batas Keamanan (Hard Caps)
Mencegah penyalahgunaan kekuasaan (Anti-Greed) dengan mengunci batas maksimal di level kode kontrak secara permanen:
- `tradingFeeBps` ≤ 500 (5,0%).
- `summonFee` ≤ 1.000 MON.
- `liquidationPlatformSplit` ≤ 5.000 (50,0%).
- `virtualMonadBps` ≤ 2.000 (20,0%).
- `graduationThreshold` ≤ 5.000.000 MON.
- `graduationFee` ≤ 5.000 MON.
- `graduationIncentive` ≤ 2.500 MON (Bounty Cap).
- `maxGenesisBuy` ≤ 50.000 MON (Absolute Limit).

### C. Mekanisme Sinkronisasi (Real-time Sync)
1. **Emit**: Kontrak memicu `ParameterUpdated` saat nilai berubah.
2. **Listen**: Go Indexer (RZUNA) menangkap event tersebut.
3. **Persist**: Indexer memperbarui tabel `platform_settings` di Postgres.
4. **Display**: Frontend UI memperbarui tampilan biaya secara real-time untuk user.
