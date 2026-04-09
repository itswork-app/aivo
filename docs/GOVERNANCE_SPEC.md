# ⚖️ Governance Specification: Aivo Power ($AIVO)
**Version:** 1.0 (Apple-Standard/Premium)
**Focus:** Long-term Sustainability & Anti-Flashloan

---

## 1. Aivo Power (AP) Calculation
Kita tidak menggunakan model 1-Token-1-Vote sederhana untuk mencegah manipulasi suara oleh whale besar yang baru masuk. Kekuatan suara (AP) dihitung berdasarkan jumlah koin dan durasi kesetiaan (*Staking Duration*).

### Formula:
$$AP = \text{Staked Amount} \times (1 + \text{Duration Multiplier})$$

| Durasi Staking | Multiplier |
| :--- | :--- |
| **No Stake** | 0x (No Voting Power) |
| **- 30 Hari** | 1.0x |
| **- 90 Hari** | 1.5x |
| **- 180 Hari** | 2.5x |
| **- 365+ Hari** | 5.0x |

---

## 2. Governance Domains (What can be voted?)
Komunitas pemegang $AIVO dapat memberikan suara pada parameter tertentu:
- **Strategic Expansion Lock**: Menyetujui atau menolak proposal pembukaan dana ekspansi untuk pembelian aset fisik (Hotel/Bangunan).
- **Global Fee Adjustments**: Perubahan nominal trading fee (dalam rentang aman 0.5% - 2.0%).
- **Ecosystem Grants**: Pendanaan untuk pengembang pihak ketiga.

---

## 3. Quorum & Approval Thresholds
Untuk memastikan keputusan bersifat representatif dan aman:

- **Quorum**: Minimal 10% dari total suplai $AIVO yang sedang di-stake harus berpartisipasi.
- **Standard Proposal**: Membutuhkan persetujuan > 50% suara.
- **Critical Expansion Proposal**: Membutuhkan persetujuan **2/3 suara** (66.7%) karena melibatkan aset fisik bernilai tinggi.

---

## 4. Multi-sig Execution (The Guardian)
Hasil voting komunitas tidak langsung mengeksekusi smart contract secara otonom (untuk mencegah *malicious proposals*). 
- **The Guardian Council**: Terdiri dari 3 dompet multi-sig (Core Founders + Trusted Advisor).
- **Role**: Mengeksekusi hasil voting yang sah setelah melewati masa **7-Day Timelock**.
- **Veto Power**: Council dapat membatalkan proposal hanya jika terbukti ada celah keamanan teknis yang membahayakan protokol secara total.

---

> [!CAUTION]
> **Anti-Flashloan Attack**: Snapshot untuk Voting Power diambil 7 hari SEBELUM proposal diajukan. Pembelian token secara mendadak melalui Flashloan tidak akan memberikan hak suara pada proposal aktif.

---

## 5. RWA Participation (Real World Utility)
Pemegang $AIVO dengan Rank **Oracle** memiliki hak suara istimewa (Special Veto) dalam pemilihan lokasi fisik ekspansi perhotelan/gedung Aivo, memberikan utilitas nyata di dunia fisik.
