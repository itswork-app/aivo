# 📑 AivoPay POS Integration Deep-Dive
**Version:** 1.0 (Apple-Standard/Premium)
**Focus:** Secure Real-World Asset (RWA) Bridge

---

## 1. Transaction Lifecycle (Physical-to-Digital)
AivoPay memungkinkan merchant fisik menerima `$AIVO` secara instan dengan verifikasi di sisi server.

### Flow Diagram:
```mermaid
sequenceDiagram
    participant Guest as Customer
    participant POS as Merchant POS/Terminal
    participant SDK as Aivo SDK
    participant API as AivoPay Gateway
    participant Chain as Monad Network

    Guest->>POS: Scan QR Code
    POS->>SDK: createPayment(amount, currency)
    SDK->>API: POST /v1/payments
    API-->>POS: payment_intent_id & user_action_uri
    Guest->>Chain: Sign Transaction ($AIVO Transfer)
    Chain-->>API: Transaction Confirmed
    API->>POS: Webhook Callback (SUCCESS)
    POS->>Guest: Payment Receipt Issued
```

---

## 2. Webhook & Callback Security (HMAC)
Untuk mencegah *spoofing*, setiap callback dari AivoPay ke server merchant menyertakan header `Aivo-Signature`.

### A. Signature Calculation
Signature dihitung menggunakan **HMAC-SHA256** dengan `client_secret` merchant sebagai kunci.
```text
Signature = hex(HMAC-SHA256(client_secret, payload_body))
```

### B. Verification Example (Node.js)
```typescript
const receivedSignature = req.headers['aivo-signature'];
const computedSignature = crypto
  .createHmac('sha256', process.env.AIVO_CLIENT_SECRET)
  .update(JSON.stringify(req.body))
  .digest('hex');

if (receivedSignature !== computedSignature) {
  throw new Error("Invalid Webhook Signature");
}
```

---

## 3. Real-time Staker Tier Discount (Utility Sync)
AivoPay secara otomatis menghitung diskon berdasarkan tier staking pengguna:
- **Pioneer**: 2% Discount
- **Sentinel**: 5% Discount
- **Legend**: 10% Discount
- **Oracle**: 20% Discount (VIP Service)

---

## 4. Error Code Mapping
Standar API responses untuk mempermudah debugging bagi developer partner:

| Code | Label | Description |
| :--- | :--- | :--- |
| `ERR_4010` | `INVALID_AUTH` | API Key atau Secret tidak valid. |
| `ERR_4020` | `INSUFFICIENT_FUNDS`| Saldo user tidak cukup di wallet. |
| `ERR_4030` | `TIER_MISMATCH`| Perubahan tier terdeteksi saat payment aktif. |
| `ERR_5000` | `CHAIN_TIMEDOUT`| Transaksi tidak muncul di Monad dalam 60 detik. |

---

## 5. Settlement & Conversion Logic
Merchant dapat memilih metode penyelesaian (*settlement*):
- **Native AIVO**: Merchant menyimpan $AIVO di wallet corporate.
- **Auto-Stable (DEX Route)**: AivoPay secara otomatis memutar $AIVO ke Stablecoin (via Managed LP di AivoVault) dan mengirimkan stablecoin ke merchant.

---

> [!IMPORTANT]
> **Idempotency**: Semua request pembayaran wajib menyertakan `idempotency_key` untuk mencegah pembayaran ganda jika terjadi *retry* jaringan.

---

> [!NOTE]
> **Developer Support**: Partner premium mendapatkan akses ke **Sandbox Environment** di testnet Monad untuk melakukan uji coba integrasi POS sebelum *Go-Live*.
