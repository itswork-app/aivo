# 🔌 B2B SDK & API Reference Guide
**Version:** 1.0 (Apple-Standard/Premium)
**Focus:** Plug-and-Play Integration for Partners

---

## 1. The @aivo/sdk (Typescript)
Library utama untuk interaksi dengan protokol Aivo di Monad Network.

### A. Initialization
```typescript
import { AivoClient } from '@aivo/sdk';

const aivo = new AivoClient({
  apiKey: 'YOUR_B2B_API_KEY',
  network: 'monad-mainnet'
});
```

### B. Arena Methods (Trading & Discovery)
- **`listTokens(filter)`**: Mendapatkan daftar token di Arena.
- **`getAlpha(tokenAddr)`**: Mengambil analisis mendalam dari Eliza OS (Rug-pull risk, Momentum).
- **`quoteSwap(amountIn, tokenOut)`**: Menghitung estimasi output berdasarkan Bonding Curve riil.

- **`deployToken(params)`**: 
  - `params: { name, symbol, description, image_url, agent_intel, initialBuyAmount }`
  - Returns: `Promise<AivoResponse<DeploymentReceipt>>`.

### D. AivoPay POS Methods (RWA Bridge)
Detail integrasi pembayaran fisik dapat dilihat di: **[AivoPay POS Deep-Dive](docs/AIVOPAY_POS_DEEP_DIVE.md)**.
- **`requestPayment(amount, currency)`**: Inisialisasi pembayaran merchant.
- **`verifyStakerTier(walletAddress)`**: Real-time tier validation.
- **`settleToStable(amountAivo)`**: Auto-conversion logic.

---

## 2. API Endpoints (Data Services)

### A. Real-time Price Feed (gRPC/Websocket)
Untuk charting tools atau bot trading:
- **Endpoint**: `stream.aivo.sh:50051`
- **Method**: `StreamPriceTicks(tokenAddress)`
- **Data**: `price, volume, timestamp, side`.

### B. Security Audit API (REST)
Untuk dompet atau aggregator yang ingin menggunakan sistem proteksi Aivo:
- **GET** `/api/v1/audit/{address}`
- **Response**:
```json
{
  "trust_score": 95,
  "verdict": "SECURE",
  "ai_analysis": "Template AivoFactory terverifikasi. No hidden mint functions.",
  "risk_flags": []
}
```

---

## 3. Aivo Widget UI (Embeddable Terminal)
Komponen React untuk integrasi instan tanpa koding logika blockchain.

```tsx
import { AivoTerminal } from '@aivo/widgets';

function PartnerApp() {
  return (
    <AivoTerminal 
      token="ADRRESS_TOKEN"
      theme="dark-cyan"
      onTradeSuccess={(tx) => console.log(tx)}
    />
  );
}
```

---

## 4. B2B Monetization Structure
- **Free**: 100 requests/min (Public data).
- **Starter (10k MON/Mo)**: 5,000 requests/min, Private gRPC access.
- **Enterprise (50k MON/Mo)**: Unlimited requests, Custom AI Character personality, White-label Terminal.

---

> [!IMPORTANT]
> **API Key Management**: Mitra B2B dapat mengelola API Key mereka melalui **Mission Control** khusus Partner. Key ini terikat pada wallet address yang melakukan pembayaran langganan.

---

> [!NOTE]
> **Zero-Drift Sync**: SDK ini secara otomatis menggunakan konstanta (math constants) yang sama dengan Smart Contract Aivo, sehingga tidak akan pernah ada perbedaan harga antara SDK dan Kontrak. 
