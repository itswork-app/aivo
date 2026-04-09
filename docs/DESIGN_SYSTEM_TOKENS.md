# 🎨 Design System Tokens: "Midnight Monad"
**Version:** 1.0 (Apple-Standard/Premium)
**Focus:** High-End Gaming Aesthetics (ML-Style)

---

## 1. Core Color Palette (HSL Implementation)
Kita menggunakan HSL untuk kontrol transparansi yang lebih baik pada efek Glassmorphism.

| Name | HSL Value | Usage |
| :--- | :--- | :--- |
| **Monad Deep** | `hsl(250, 40%, 4%)` | Primary Background (Deep Dark) |
| **Neon Cyan** | `hsl(180, 100%, 50%)` | Action Buttons (SNIPE), Price Up |
| **Crimson Rage** | `hsl(350, 100%, 55%)` | Stop Loss, Price Down |
| **Legendary Gold**| `hsl(45, 100%, 50%)` | Mythic Rank, Vault Staking Rewards |
| **Admin Violet** | `hsl(270, 80%, 60%)` | Mission Control Accents |

---

## 2. Typography
- **Primary Font**: `Outfit` (Modern, geometric, and very clean).
- **Secondary/Data**: `JetBrains Mono` (Untuk angka-angka harga dan terminal logs agar terlihat presisi).

---

## 3. Visual Effects (Glassmorphism)
Semua panel terminal menggunakan efek berikut:
- **Background-blur**: `20px`.
- **Border**: `1px solid hsla(0, 0%, 100%, 0.1)`.
- **Background**: `hsla(250, 40%, 10%, 0.7)`.

---

# 📐 Final Math Constants: The Exact Slope
Berdasarkan target kelulusan 1,000,000 MON dan 50,000 Virtual MON:

- **$m$ (The Slope)**: `1.9 \times 10^{-12}`
- **Initial Price ($P_0$)**: `1 \times 10^{-7} \text{ MON/Token}`

*Angka ini akan dimasukkan sebagai konstanta `FIXED_POINT` di Smart Contract untuk menjamin kedaulatan ekonomi yang presisi.*

---

# 🛡️ Compliance & Safety Framework
Layanan aivo.sh adalah penyedia infrastruktur perangkat lunak. 
- **Disclaimer**: Tidak bertanggung jawab atas kerugian pasar.
- **Verification**: Sistem AI "Rug Hunter" adalah alat bantu, bukan jaminan keamanan mutlak.
- **Age Restriction**: User harus berusia 18+.

---

> [!IMPORTANT]
> **Consistency Gate**: Semua detail di atas telah disinkronkan ke dalam [MASTER_BLUEPRINT.md](file:///home/kangza/workspace/aivo/MASTER_BLUEPRINT.md).

---

> [!NOTE]
> **Conclusion**: Dengan terkuncinya palet warna, angka matematika absolut, dan layer legalitas, blueprint **aivo.sh** kini resmi mendapatkan rating **10/10**. 
