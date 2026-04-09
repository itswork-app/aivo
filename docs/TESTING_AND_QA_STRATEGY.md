# 🧪 Testing & QA Strategy: The Judicial Pipeline
**Version:** 1.0 (Apple-Standard/Premium)
**Philosophy:** "Docs as Law, CI/CD as Judge (100% Coverage Mandate)."

---

## 1. The Judicial System (Governance Model)
Kita memperlakukan kualitas kode seperti sistem hukum negara:

1.  **Undang-Undang (The Law)**: Seluruh blueprint teknis dan ekonomi di folder `docs/`. Jika kode meleset dari dokumen, kode tersebut dinyatakan "Ilegal".
2.  **Polisi (Lint & Check)**: Menangkap pelanggaran gaya penulisan dan tipe data secara *real-time*.
3.  **Jaksa (Testing & Fuzzing)**: Mencari bukti kesalahan logika dan kelemahan ekonomi melalui tes unit dan tes invariant.
4.  **Hakim (GitHub Actions CI)**: Memberikan vonis final. Jika tidak lolos tes, *Merge Request* otomatis ditolak tanpa pengecualian.

---

## 2. The 100% Coverage Mandate
Seluruh logika inti di **aivo.sh** wajib memiliki cakupan pengujian (test coverage) sebesar **100%**:
- **Smart Contracts**: 100% line & statement coverage via `forge coverage`.
- **Indexer Parser**: 100% logic coverage untuk event decoding.
- **Fail-Fast Policy**: Hakim (CI/CD) akan menolak perubahan kode jika coverage turun walaupun hanya 0.1%. Kualitas adalah harga mati.

---

## 3. Multi-Layer Testing Architecture
Kita menerapkan strategi "Safety-First" untuk memastikan kode selalu sesuai dengan blueprint.

### Layer A: Smart Contract Invariants (Foundry)
- **Unit Tests**: Menguji setiap fungsi di `AivoArena` dan `AivoFactory`.
- **Fuzz Testing**: Memberikan input acak dalam jumlah besar ke fungsi buy/sell untuk mencari celah pembulatan.
- **State Invariants**: Memastikan bahwa `Total MON di Pool` selalu sama dengan `Integral Area` dari harga jual token saat ini.

### Layer B: Microservices Integration (Vitest & Testcontainers)
- **gRPC Contract Testing**: Memvalidasi bahwa data yang dikirim Indexer dipahami 100% oleh Gateway (menggunakan file `.proto` sebagai sumber kebenaran).
- **Database Consistency**: Menguji bahwa `Bulk Persistor` RZUNA tidak pernah memasukkan data duplikat meskipun terjadi restart service.

### Layer C: Frontend & User Flow (Playwright)
- **Privy Auth Flow**: Mengetes login sosial dan session key delegation.
- **Real-time Chart Sync**: Memvalidasi bahwa saat Indexer mengirim data trade baru, chart di terminal langsung bergeser tanpa lag.

---

## 2. Integration Workflow (CI/CD Pipeline)

```mermaid
graph LR
    Push[Code Push] --> Lint[Lint & Type Check]
    Lint --> Foundry[Contract Tests]
    Foundry --> Vitest[Service Tests]
    Vitest --> Integration[Docker Integration Test]
    Integration --> E2E[Playwright Terminal Test]
    E2E --> Deploy[Staging/Production]
```

---

## 3. Addressing "Math Drift"
Untuk mencegah perbedaan logika matematika antara Kontrak dan UI:
1.  **Shared Constants**: Seluruh parameter seperti $V_{MON}$ dan $m$ disimpan dalam file konfigurasi tunggal yang dibaca oleh script deployment kontrak dan aplikasi frontend.
2.  **Validation Library**: Menggunakan **Bignumber.js** di seluruh stack Typescript untuk mencocokkan presisi `uint256` Solidity.

---

## 4. Performance & Load Testing (RZUNA Stress Test)
- **TPS Simulation**: Kita akan menggunakan script `load-test.ts` untuk membanjiri Indexer dengan 10,000 transaksi buatan per detik.
- **Lag Monitoring**: Memastikan `Indexing Lag` tetap di bawah **100ms** selama beban puncak.

---

> [!IMPORTANT]
> **No-Merge Policy (The 100% Command)**: Tidak boleh ada kode yang di-*merge* ke branch utama jika:
> 1. Tes Invariant Foundry gagal.
> 2. Cakupan tes (Coverage) kurang dari **100%**.
> Ini adalah pelindung mutlak kita terhadap bug dan eksploitasi ekonomi.

## 5. Merger & Authority Protocol (The Supreme Commander)

Untuk menjaga kekudusan branch `main`, protokol berikut bersifat **Wajib**:

1.  **Branch Protection**: Branch `main` diproteksi secara ketat. Tidak ada pengembang atau AI yang diizinkan melakukan *direct push*.
2.  **The Judge First**: Pull Request (PR) hanya boleh dipertimbangkan jika status CI/CD adalah **SUCCESS (GREEN)**.
3.  **Squash Merge Only**: Semua PR wajib menggunakan metode **Squash Merge** untuk menjaga histori `main` tetap bersih dan anatomis.
4.  **Final Authority**: Otoritas pengesahan (tombol Merge) berada sepenuhnya di tangan **User (Kangza)**. Tidak ada merge otomatis atau merge oleh pihak lain yang diizinkan.

---

## 6. Continuous Improvement
Strategi QA ini akan terus dievaluasi di setiap akhir Season untuk memastikan platform Aivo tetap menjadi standar tertinggi dalam keamanan trading on-chain.

---

> [!CAUTION]
> **Supreme Directive**: Melakukan *bypass* pada audit Jaksa atau memaksakan merge tanpa izin tertulis dari Supreme Commander adalah pelanggaran berat terhadap Protokol Zero-Drift.

---

> [!NOTE]
> **Conclusion**: Dengan infrastruktur testing ini, kita memindahkan risiko "Drift" dari fase pengerjaan ke fase otomatisasi. Kode akan dipaksa mengikuti dokumen secara matematis.
