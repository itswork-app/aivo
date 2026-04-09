# 🕹️ Admin God Mode: Mission Control Specification
**Version:** 1.0 (Apple-Standard/Premium)
**Status:** High-Level Oversight Spec

---

## 1. The Vision: Mission Control Center
God Mode adalah dashboard internal eksklusif bagi tim inti (**aivo.sh**) untuk memantau kesehatan ekosistem dan melakukan intervensi operasional secara real-time.

---

## 2. Core Admin Powers (The God Mode)

### A. Protocol Intervention
- **Global Circuit Breaker**: Menghentikan seluruh fungsi buy/sell di `AivoArena` dalam kondisi darurat.
- **Token Blacklisting**: Membekukan perdagangan pada token spesifik (misal: jika ada pelanggaran hak cipta atau konten ilegal).
- **Manual Graduation**: Meluluskan token ke DEX secara manual jika terjadi *stuck* di level indexing.

### B. Parameter Tuning (Dynamic Adjustment)
Admin dapat menyesuaikan konstanta ekonomi tanpa redeploy:
- Menyesuaikan **Summoning Fee** (saat MON naik/turun drastis).
- Mengubah **Revenue Split** (pembagian ke Prize Pool vs Real Yield).
- Menyesuaikan **Scaling Thresholds** untuk Indexer.

### C. AI Agent Oversight
- **Manual Override**: Mengubah instruksi (*character file*) agen Eliza OS secara real-time.
- **Activity Kill-Switch**: Mematikan agen tertentu (misal: Hype-Man) jika terdeteksi spamming.
- **Memory Wipe**: Menghapus memori jangka pendek agen jika terjadi halusinasi berat.

### D. Financial Command
- **Vault Management**: Melihat total TVL di across `AivoVault` dan `AivoArena`.
- **Fee Collection**: Memicu penarikan platform fees ke wallet perbendaharaan (*Treasury*).

---

## 3. UI/UX: Mission Control Interface
Berbeda dengan terminal user yang bergaya "Arena", Admin Dashboard bergaya **Cyber-Control Center**:
- **Real-time Map**: Visualisasi aliran transaksi di seluruh Jaringan Monad.
- **Alert Center**: Notifikasi merah jika Indexer mengalami lag > 1 detik atau ada anomali volume.
- **One-Click Bans**: Tombol cepat untuk membekukan token langsung dari daftar live-feed.

```mermaid
graph LR
    SuperAdmin[Super Admin] -->|Multi-sig| ProtocolChange[Emergency Stop / Param Update]
    Finance[Financial Officer] -->|Session Auth| FeeUpdate[Adjust Fees / Treasury]
    Tech[Technical Lead] -->|Session Auth| FreezeMarket[Freeze Token / Reset Agent]
    Mod[Moderator] -->|Standard Auth| UserBan[Ban User / Hide Content]
```

---

## 4. Technical Guardrails (Security)

### A. Enterprise Multi-sig Integration (Google Cloud KMS)
Seluruh fungsi "God Mode" di Smart Contract berakar dari **`AccessControl`** yang dihubungkan ke **On-Chain Multi-sig Wallet**. Namun, untuk mencapai keamanan tingkat bank (Bank-Grade Security), kunci utama para penandatangan (*Signers*) tidak disimpan di dompet fisik biasa (seperti Ledger atau Metamask). 

Kunci *Signer* mutlak dikelola oleh **Google Cloud KMS (Key Management Service)**. KMS menyimpan kunci privat dalam HSM (Hardware Security Module) tersertifikasi yang tidak dapat diekstraksi ke luar cloud. 

**Flow Penandatanganan (Viem Integration):**
1. Dashboard Mission Control mensimulasikan permintaan mutasi struktur kontrak.
2. Server backend merakit transaksi menggunakan pustaka **`viem`** (`prepareTransactionRequest`).
3. Hash transaksi dikirim via API secara internal ke Google Cloud KMS untuk ditandatangani.
4. Payload transaksi yang sudah sah secara Kriptografi akan dipancarkan ke RPC Monad oleh *Viem*.
Dengan format hibrida ini, kita memiliki perisai ganda: Autentikasi Cloud IAM (Role-based KMS access) dan Verifikasi Blockchain (On-chain Threshold).

### B. RBAC (Role-Based Access Control)
Kita membagi akses berdasarkan tanggung jawab (Segregation of Duties):

| Role | Access Level | Responsibilities |
| :--- | :--- | :--- |
| **SUPER_ADMIN** | **Total God Mode** | Akses Multi-sig penuh. Bisa menambah/menghapus admin lain, mengubah kontrak inti, dan melakukan Emergency Stop. |
| **FINANCIAL_OFFICER**| **Treasury & Fees** | Mengatur Summoning Fee, menarik platform fees ke Treasury, dan mengelola alokasi Real Yield/Prize Pool. |
| **TECHNICAL_LEAD** | **Market & Infrastructure**| Membekukan (freeze) token, mengontrol parameter Indexer, mengelola API/SDK B2B, dan force-restart AI Agents. |
| **MARKETING_LEAD** | **Growth & Engagement** | Mengatur push notifications, trigger event "Mega Kill" manual, dan akses analitik perilaku user. |
| **INVESTOR_VIEW** | **Read-Only Audit** | Akses ke dashboard TVL, pendapatan protokol, dan histori trade tanpa kekuatan mutasi/intervensi. |
| **MODERATOR** | **Compliance & Safety** | Banning user, menghapus konten ilegal, dan memantau chat/logs tanpa kekuatan finansial/kontrak. |

### C. Admin Activity Logs
Setiap perintah yang dieksekusi melalui Mission Control akan:
1.  Disimpan di database PostgreSQL (`admin_logs`).
2.  Dipancarkan ke channel privat Discord/Telegram internal tim sebagai notifikasi.

---

> [!WARNING]
> **Privileged Access Risk**: God Mode adalah target utama hacker. Akses ke Mission Control wajib dilindungi oleh **Privy Admin Whitelist** + **Hardware Security Key (MFA)**.

---

> [!NOTE]
> **Conclusion**: Dengan Mission Control yang kuat, aivo.sh bukan hanya sebuah platform otonom, tetapi ekosistem yang bisa dikendalikan secara presisi melalui ujung jari Anda.
