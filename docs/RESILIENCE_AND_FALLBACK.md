# 🛠️ Resilience & Infrastructure Fallback Protocol
**Version:** 1.0 (Apple-Standard/Premium)
**Focus:** 99.9% Trading Uptime

---

## 1. RPC Failover Strategy
Terminal trading tidak boleh "buta" jika RPC provider utama (misal: Node Internal) mengalami gangguan.

| Priority | Type | Provider | Trigger Condition |
| :--- | :--- | :--- | :--- |
| **P1** | **Primary (Lean)** | Premium External RPC (Ankr/Lava/Partner) | Default. |
| **P2** | **Secondary** | Monad Public RPC | Latensi P1 > 500ms. |
| **P3** | **Empire Mode** | Self-Hosted Node (Phase 2 Migration) | Saat infrastruktur internal aktif. |

### Auto-Switching Logic
`AivoClient` SDK akan memantau kesehatan RPC setiap 5 detik. Jika terdeteksi gangguan, klien akan beralih secara otonom tanpa memerlukan refresh halaman oleh user.

---

## 2. Indexer Lag Mitigation (RZUNA Health)
Jika Indexer Go kita mengalami *lag* > 5 blok dibanding *Chain Head*:
1. **Warning State**: Terminal memunculkan indikator kuning "Indexer Lag Detected".
2. **Hybrid Reading**: Terminal beralih dari membaca data terindeks (Postgres) ke pembacaan langsung (*Live Query*) dari RPC Monad untuk state saldo dan harga terbaru.
3. **Write Protection**: Tombol trading tetap aktif, namun sistem memberikan peringatan slippage karena data charting mungkin sedikit tertinggal.

---

## 3. Frontend Redundancy & Edge Failover
- **Vercel Edge Network**: UI terminal disebarkan secara global.
- **IPFS Fallback**: Versi statis terminal trading selalu di-deploy ke IPFS. Jika domain `aivo.sh` disita atau Vercel mati, pengguna tetap bisa mengakses terminal melalui IPFS gateway.

---

## 4. Emergency "Circuit Breaker" (Admin Only)
Dalam kondisi peretasan ekstrem pada protokol eksternal yang terhubung (misal: Ambient Finance):
- **Action**: Mission Control memicu fungsi `pauseTrading()` di `AivoArena`.
- **Constraint**: Hanya dapat mematikan fitur "Buy". Fitur "Sell" (Exit) harus selalu tetap terbuka untuk melindungi hak user menarik MONAD mereka.

---

> [!CAUTION]
> **Exit-only Mode**: Sistem dirancang agar dalam kondisi bencana paling parah sekalipun, kontrak selalu mengizinkan user menarik modal riil mereka melalui fungsi *contract interaction* langsung di Monad Explorer.
