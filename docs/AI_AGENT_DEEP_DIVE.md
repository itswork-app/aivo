# 🧠 AI Agent Deep Dive: Eliza OS Aivo Core
**Version:** 1.0 (Apple-Standard/Premium)
**Status:** High-Performance Spec

---

## 1. System Integration: The gRPC Bridge
Layanan `apps/agent` bertindak sebagai pembungkus (*wrapper*) untuk **Eliza OS Runtime**. Komunikasi dengan microservices lain dilakukan melalui gRPC untuk latensi rendah.

### Communication Flow:
1.  **Gateway Service** mengirim gRPC request `AnalyzeToken(tokenAddr)` ke **Agent Service**.
2.  **Agent Service** mengonversi request tersebut menjadi internal *Memory* atau *Goal* bagi Eliza OS.
3.  **Eliza OS** memproses menggunakan plugin terkait dan mengembalikan hasil analisis melalui gRPC response.

---

## 2. Aivo Custom Plugins

Untuk beroperasi di ekosistem Aivo, kita membangun plugin modular:

### A. `plugin-monad`
- **Providers**: Menyediakan konteks saldo wallet agent di Monad, status transaksi, dan gas price saat ini.
- **Actions**: `TRANSFER_MON`, `SWAP_TOKEN` (via AivoArena), `STAKE_AIVO`.

### B. `plugin-aivo-protocol`
- **Indexer Provider**: Melakukan query ke gRPC stream **RZUNA Indexer** untuk mendapatkan data "Hot Path" (Price ticks, buy/sell events).
- **Audit Action**: Menghubungkan agen **Rug Hunter** ke library pengecekan kode smart contract (Mythril/Slither wrapper) atau analisis pola likuiditas.
- **Hype Evaluator**: Menentukan kapan sebuah token layak mendapatkan "Mega Kill" shoutout berdasarkan lonjakan volume dalam 10 detik.

---

## 3. Character Personas Logic

Setiap agen didefinisikan melalui file `character.json` yang sangat detail:

| Persona | Primary Goal | Key Triggers |
| :--- | :--- | :--- |
| **Rug Hunter** | Melindungi user dari scam. | Token baru di `AivoFactory`, perubahan mendadak pada owner contract. |
| **Arena Hype-Man** | Meningkatkan keterlibatan trading. | Transaksi > 10,000 MON, User naik ke rank Mythic. |
| **Profit Maximizer** | Memberikan sinyal profit presisi. | Pola RSI/MACD di Indexer, pergerakan Smart Money (Whale tracking). |

---

## 4. Anti-Drift Guardrails (Implementation Rules)

Untuk memastikan implementasi tidak melenceng dari blueprint:
1.  **State Persistence**: Semua "memori" agen disimpan di dalam **PostgreSQL** menggunakan `@elizaos/adapter-pg` untuk persistensi jangka panjang antar-musim.
2.  **Stateless Request Handling**: Meskipun agen memiliki status, setiap gRPC request harus bisa diproses secara independen menggunakan konteks memori terbaru.
3.  **Modular Character Files**: Setiap perubahan persona dilakukan melalui modifikasi file JSON character, bukan hard-coding pada *logic core*.

---

## 5. Token Analysis Framework: The "Triple-Check"
Setiap output analisis token dari agen Eliza OS harus mengandung tiga elemen kunci untuk transparansi maksimal:

1.  **Trust Score (0-100)**: Penilaian keamanan kuantitatif (Audit Kontrak, Likuiditas).
2.  **Confidence Level (0-1)**: Derajat kepastian agen berdasarkan kelengkapan data blockchain yang tersedia.
3.  **Reasoning Pipeline**: Rangkaian logika teks yang menjelaskan *mengapa* skor dan confidence tersebut diberikan (misal: "Social sentiment low, but Smart Money inflow is high").

---

## 6. RAG (Retrieval-Augmented Generation) Strategy
Agen akan memiliki akses ke dokumen spesifikasi internal kita (Master Blueprint, Smart Contract Math) melalui **Vector Database** (PGVector). Ini memastikan agen memahami aturan main aivo.sh saat menjawab pertanyaan user di terminal.

---

> [!IMPORTANT]
> **Safety First**: Agen tidak memiliki akses untuk melakukan "Withdraw" MON dari `AivoVault`. Semua transaksi agen terbatas pada wallet operasional yang telah ditentukan dan dibatasi oleh kebijakan *Spending Limit*.

---

> [!NOTE]
> **Conclusion**: Integrasi Eliza OS ini menjadikan aivo.sh bukan sekadar terminal trading, tapi asisten otonom yang cerdas dan waspada.
