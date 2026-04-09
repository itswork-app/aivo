# 🎨 UI/UX Design Concept: The Aivo Terminal
**Version:** 1.0 (Apple-Standard/Premium)
**Status:** Draft for Review

---

## 1. Design Philosophy: "Mobile-First Arena"
Interface **aivo.sh** dirancang dengan pendekatan **Mobile-First**. Mengingat kecepatan eksekusi yang dibutuhkan di Monad Network, terminal ini harus dapat dioperasikan sepenuhnya dengan satu jempol. Kita mengadopsi struktur navigasi game MOBA (Mobile Legends) untuk memberikan kenyamanan maksimal bagi para "Degens" yang aktif di perangkat mobile.

---

## 2. Visual Palette & Typography

- **Primary Colors**: Monad Purple (#836EFB), Electric Neon (#00FFA3), Deep Space Black (#050505).
- **Surface**: Glassmorphism (Frosted glass effect) dengan blur tinggi dan border tipis mengkilap.
- **Typography**: 
    - **Headings**: *Outfit* atau *Clash Display* (Bold, Modern).
    - **Data/Trading**: *JetBrains Mono* (High readability untuk angka).

---

## 3. Key Modules (The Interface)

### A. The Arena Wall (Trading View)
Bukan sekadar chart TradingView biasa.
- **ML-Style Events**: Muncul notifikasi "MEGA KILL!" atau "RAMPAGE!" ketika ada trade di atas 10 MON.
- **Sniper Radar**: Panel samping yang menunjukkan token baru rilis dengan status *Trust Score* dari Agent **Rug Hunter**.
- **One-Click Snipe**: Tombol besar yang dapat di-*custom* jumlahnya (misal: 0.1, 1, 5 MON) untuk eksekusi tanpa konfirmasi berulang.

### B. The Hero Profile (User Stats)
Visualisasi dari kemajuan user.
- **Rank Badge**: Animasi badge yang berubah dari perunggu (Warrior) hingga bercahaya neon (Mythic).
- **PnL Heatmap**: Grafik performa harian yang terlihat seperti *Power Level* karakter game.
- **Inventory**: Daftar aset $AIVO dan token Arena yang sedang di-*hold*.

### C. The Bottom Navigation Dock (The ML-Style Bar)
Ini adalah pusat navigasi aplikasi yang selalu menempel di bagian bawah layar (Sticky Bottom).
- **Icons**: Menggunakan icon premium bergaya neon-3D.
- **Menu Layout**:
    1. **Arena**: (Home) Daftar token & Global Chat.
    2. **Rank**: Leaderboard & Season progress.
    3. **The Vault**: (Central Highlight) Tombol staking $AIVO dengan efek glow.
    4. **Graveyard**: Monitoring extraksi likuiditas.
    5. **Account**: Profil, Portfolio, & Settings.

### D. The Graveyard Visualizer (Mobile Optimized)
Area transparansi ekonomi dalam format scrollable list.
- **Visual**: Card-based design dengan progress bar "Recycling..." yang responsif.
- **Real-time Counter**: Floating MON particles yang mengalir ke arah menu "The Vault" saat dividen bertambah.

---

## 4. Interaction Model: "One-Thumb Execution with Privy Security"

Setiap interaksi yang melibatkan mutasi aset di Monad Network harus melewati lapisan keamanan **Privy**.

1. **Discovery & Snipe**: Floating Action Button (FAB) di pojok kanan bawah terminal untuk memicu panel "Quick Snipe" instan.
2. **One-Time Session Signature**: Saat pertama kali membuka terminal, user melakukan tanda tangan (signature) untuk meluncurkan "Trading Session".
3. **Seamless Execution (One-Click)**: Setelah sesi aktif, setiap penekanan tombol "SNIPE" akan mengeksekusi transaksi secara instan tanpa popup konfirmasi, memberikan sensasi secepat CEX.
4. **Gesture Controls**: Swipe kiri-kanan pada chart untuk beralih antar pasangan token Arena yang sedang populer.
5. **Tactile Feedback**: Setiap "Snipe" yang sukses memberikan getaran haptic yang solid (Heavy impact feedback).

---

## 5. Micro-Animations & Feedback

- **Haptic (Mobile)**: Getaran halus saat trade tereksekusi.
- **Sound Design**: Efek suara sintetis premium saat navigasi (mirip UI futuristik Apple Vision Pro namun dengan energi gaming).
- **Transitions**: Slide dan blur transisi antar halaman untuk kesan aplikasi yang sangat responsif.

---

## 6. Layout Wireframe Logic

```text
+-------------------------------------------------------+
|  [Logo]   [Arena]  [Vault]  [Graveyard]    [Profile]  |
+-------------------------------------------------------+
| [   Sniper Radar  ] | [      Main Arena Chart      ]  |
| - Token A (98/100)  | |          (ML-Style)        ]  |
| - Token B (Risky)   | |                            ]  |
+---------------------+ +-------------------------------+
| [ Recent Battles  ] | [  One-Click Action  Panel   ]  |
| - 0x123 Buy 2 MON | | [ 0.1 ] [ 1 ] [ 5 ] [ MAX ] |  |
| - 0x456 Sell 1 MON| | [      SNIPE NOW !!      ] |  |
+-------------------------------------------------------+
```

---

## 6. Technical UI Stack (The "Gaming" Frontend)

Untuk mencapai performa dan estetika tingkat tinggi tanpa biaya lisensi berbayar, kita menggunakan stack berikut:

- **Framework**: **Next.js (App Router)** - Untuk rendering cepat dan SEO.
- **Styling**: **TailwindCSS** (Layouting) + **CSS Modules** (Advanced Shaders & Effects).
- **Animation Engine**: **Framer Motion** - Kunci animasi halus (Rank Badge, Hover effects, Popups).
- **Component Primitives**: **Radix UI** - Headless components untuk kestabilan UI.
- **Iconography**: **Lucide React** dengan integrasi efek neon/glow.
- **Charting**: **TradingView Lightweight Charts** - Performa chart tercepat untuk perangkat mobile, ditenagai langsung oleh **Native RZUNA OHLCV Engine** untuk latensi nol.
- **Visual Effects**: Custom Glassmorphism & Gradient Mesh (Standard CSS).

---

> [!IMPORTANT]
> **Performance First**: Seluruh animasi harus dioptimalkan untuk perangkat mobile dengan RAM terbatas, mengutamakan penggunaan *hardware acceleration* (GPU) via Framer Motion.


---

## 7. Advanced Analytical Widgets (Professional Tools)
Untuk menarik trader pro, Terminal UI menyertakan alat analisis on-chain instan:

### A. Live Depth Map (Bonding Curve Visualizer)
- **Visual**: Grafik histogram hijau-merah yang menunjukkan kedalaman order beli/jual. 
- **Unique Logic**: Menampilkan "Bantalan" (Virtual Liquidty) secara visual sehingga trader tahu seberapa banyak volume yang dibutuhkan untuk menaikkan harga atau menjatuhkannya (Price Stability Visualizer).

### B. Holder Distribution (The Rug-Radar)
- **Visual**: Donut chart interaktif yang menunjukkan distribusi suplai.
- **Micro-Interaction**: Klik pada slice untuk melihat alamat wallet (lewat Monad Explorer) dan *Trust Score* individu jika terdeteksi sebagai whale/dev.

### C. Live Kill-Feed (The Momentum Stream)
- **Visual**: Rolling ticker di bagian bawah atau samping chart.
- **Gaming Feedback**: 
    - Buy > 1 MON: "KILL!"
    - Buy > 5 MON: "UNSTOPPABLE!!"
    - Buy > 10 MON: "GODLIKE!!!"
    - Sell > 5 MON: "DEFEATED..." (Dengan efek filter warna merah pada seluruh layar sesaat).

---

> [!TIP]
> **Aesthetic Goal**: Dokumen ini memastikan tim desain membangun interface yang terasa "Mahal" namun sangat "Adiktif" dan "Cepat".

---

> [!NOTE]
> **Conclusion**: Seluruh spek dokumen detail (Contract, Agent, DB/API, Tokenomics, UI/UX) telah selesai. Apakah Anda ingin saya menambahkan dokumen **Launch Strategy (Go-To-Market)** atau kita langsung lanjut ke tahap inisialisasi **Monorepo**?
