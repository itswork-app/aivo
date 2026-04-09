# 📈 Market Intelligence: OHLCV Aggregator Spec
**Version:** 1.0 (Apple-Standard/Premium)

## 1. Executive Summary
Aivo Market Intelligence (AMI) adalah pilar profitabilitas kedua bagi platform Aivo. Selain biaya perdagangan, Aivo akan memonetisasi data granular Bonding Curve. RZUNA Engine akan melakukan agregasi trade mentah menjadi data **Candlestick (OHLCV)** secara internal, menghindari ketergantungan pada indexer eksternal yang mahal.

## 2. Data Structure (Candle)
Setiap "Lilin" (Candle) mewakili pergerakan harga dalam jendela waktu tertentu:

| Field | Type | Description |
| :--- | :--- | :--- |
| **TokenID** | uint | Foreign key ke tabel tokens. |
| **Interval** | enum | 1m, 5m, 15m, 1h, 4h, 1d. |
| **Open** | numeric | Harga (MON) saat interval dimulai. |
| **High** | numeric | Harga tertinggi yang dicapai dalam interval. |
| **Low** | numeric | Harga terendah yang dicapai dalam interval. |
| **Close** | numeric | Harga saat interval berakhir. |
| **Volume** | numeric | Total volume MON yang diperdagangkan. |
| **Timestamp** | tstz | Awal waktu bucket interval. |

## 3. Aggregation Strategy: Real-Time Stream
Untuk menjamin chart di **Arena Terminal** selalu sinkron dengan detak jantung blockchain:

1.  **New Trade Trigger**: Setiap kali `ArenaParser` menyimpan trade baru, trigger `UpdateCandle` dipicu.
2.  **Bucket Upsert**: Sistem mencari bucket waktu saat ini (misal: Menit 42).
    - Jika sudah ada: Update High, Low, Close, dan akumulasi Volume.
    - Jika belum ada: Buat baris baru (Open = Price, High = Price, Low = Price, Close = Price).
3.  **Redis Cache Refresh**: Setelah update Postgres, data Candle terbaru disimpan di Redis untuk melayani API dalam <5ms.

## 4. Retention Policy (Saleable Data)
Untuk optimasi storage tanpa kehilangan nilai sejarah:
- **1m Candles**: Retensi 7 Hari (Paling detail).
- **5m/15m Candles**: Retensi 30 Hari.
- **1h/1d Candles**: Retensi Permanen (Data sejarah jangka panjang).

## 5. API Exposure (ConnectRPC)
Frontend akan mengonsumsi data via:
`rpc GetOHLCV(OHLCVRequest) returns (OHLCVResponse);`
