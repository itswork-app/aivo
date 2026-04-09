# 🛡️ Zod Schema & Type Definition
**Version:** 1.0 (Apple-Standard/Premium)
**Status:** Draft for Review

---

## 1. Schema Philosophy
Dalam arsitektur monorepo kita, **Zod** bertindak sebagai *Single Source of Truth* untuk validasi data lintas aplikasi (Next.js, Elysia, dan Eliza OS). Semua data yang masuk melalui API atau diproses oleh AI Agent harus lulus validasi Zod untuk menjamin integritas sistem dan mencegah kegagalan runtime.

---

## 2. Core Entity Schemas

### A. User & Identity
```typescript
import { z } from "zod";

export const UserSchema = z.object({
  id: z.string().uuid(),
  walletAddress: z.string().regex(/^0x[a-fA-F0-9]{40}$/, "Invalid Monad Address"),
  username: z.string().min(3).max(20),
  totalXp: z.number().int().nonnegative(),
  rankId: z.string().uuid(),
  createdAt: z.date(),
});

export type User = z.infer<typeof UserSchema>;
```

### B. Token Arena
```typescript
export const TokenStatusSchema = z.enum(["ARENA", "GRADUATED", "GRAVEYARD"]);

export const TokenSchema = z.object({
  id: z.string().uuid(),
  address: z.string().regex(/^0x[a-fA-F0-9]{40}$/),
  creatorId: z.string().uuid(),
  name: z.string().min(1),
  symbol: z.string().min(1).max(10),
  status: TokenStatusSchema,
  trustScore: z.number().min(0).max(100),
  totalFees: z.string(), // BigInt representation
  graduatedAt: z.date().optional(),
});

### C. Token Summoning (Creation Form)
Schema untuk validasi data saat user melakukan "Summon Token".
```typescript
export const SummonTokenSchema = z.object({
  name: z.string().min(1).max(32),
  symbol: z.string().min(1).max(8).toUpperCase(),
  description: z.string().max(1000),
  image_url: z.string().url().refine((url) => url.startsWith("ipfs://")),
  banner_url: z.string().url().refine((url) => url.startsWith("ipfs://")).optional(),
  socials: z.object({
    twitter: z.string().url().optional(),
    telegram: z.string().url().optional(),
    website: z.string().url().optional(),
    discord: z.string().url().optional(),
  }),
  agent_intel: z.string().max(2000).describe("Pitch/Intel for Eliza OS analysis"),
  tags: z.array(z.string().max(20)).max(5),
  initial_buy_amount: z.string().describe("Amount in MON units"),
});
```
```

### C. Trade & Transaction
```typescript
export const TradeTypeSchema = z.enum(["BUY", "SELL"]);

export const TradeSchema = z.object({
  id: z.string().uuid(),
  tokenId: z.string().uuid(),
  userId: z.string().uuid(),
  type: TradeTypeSchema,
  source: z.enum(["ARENA", "AMBIENT"]),
  amountMonad: z.string(), // BigInt
  amountToken: z.string(), // BigInt
  feePaid: z.string(),    // BigInt
  txHash: z.string().startsWith("0x"),
  timestamp: z.date(),
});

### D. Charting & Indicators (Time-Series)
Schema untuk komponen trading chart di Terminal UI.
```typescript
export const CandleIntervalSchema = z.enum(["1m", "5m", "15m", "1h", "4h", "1d"]);

export const CandleSchema = z.object({
  tokenAddress: z.string().regex(/^0x[a-fA-F0-9]{40}$/),
  interval: CandleIntervalSchema,
  timestamp: z.number().describe("Bucket opening time (Unix)"),
  open: z.string(),
  high: z.string(),
  low: z.string(),
  close: z.string(),
  volume: z.string(),
  buyVolume: z.string(),  // Support for Volume Delta Analysis
  sellVolume: z.string(), // Support for Volume Delta Analysis
});

export const TechnicalIndicatorSchema = z.object({
  rsi: z.number().min(0).max(100).optional(),
  ema: z.object({
    short: z.string(), // EMA 9/21
    long: z.string(),  // EMA 50/200
  }).optional(),
  aiSentinelScore: z.number().min(0).max(100).optional(), // Eliza OS Real-time Sentiment
});
```
```

---

## 3. Action Schemas (API / AI Agent)

### A. Snipe Action
Digunakan oleh Terminal dan Eliza OS untuk eksekusi cepat.
```typescript
export const SnipeActionSchema = z.object({
  tokenAddress: z.string().regex(/^0x[a-fA-F0-9]{40}$/),
  amountMonad: z.string(), // BigInt string
  maxSlippage: z.number().min(0).max(100).default(5), // Persentase
});
```

### B. B2B Subscription
```typescript
export const B2BSubscriptionSchema = z.object({
  organizationName: z.string(),
  apiKey: z.string(),
  tier: z.enum(["BASIC", "PRO", "ENTERPRISE"]),
  active: z.boolean(),
});
```

---

## 4. Environment Variables Validation
Memastikan semua layanan memiliki konfigurasi yang benar saat *startup*.
```typescript
## 4. Environment Variables Validation (Shared)
```typescript
export const InternalEnvSchema = z.object({
  // Infrastructure
  DATABASE_URL: z.string().url(),
  REDIS_URL: z.string().url(),
  
  // Monad Network
  MONAD_RPC_URL: z.string().url(),
  MONAD_WSS_URL: z.string().url(),
  MONAD_CHAIN_ID: z.number().int(),
  
  // Aivo Protocol
  AIVO_FACTORY_ADDRESS: z.string().startsWith("0x"),
  AIVO_FEES_COLLECTOR: z.string().startsWith("0x"),
  
  // gRPC internal (Service-to-Service)
  INTERNAL_PORT_GATEWAY: z.coerce.number().default(50051),
  INTERNAL_PORT_AGENT: z.coerce.number().default(50052),
  INTERNAL_PORT_INDEXER: z.coerce.number().default(50053),

  // External Keys
  PRIVY_APP_ID: z.string(),
  LLM_API_KEY: z.string(),
});

### E. Advanced Analytics (HODL & Depth)
Schema untuk transparansi kepemilikan dan kedalaman pasar Arena.
```typescript
export const HolderSchema = z.object({
  address: z.string().regex(/^0x[a-fA-F0-9]{40}$/),
  amount: z.string(),   // BigInt
  percentage: z.number().min(0).max(100),
  isCreator: z.boolean(),
  rank: z.enum(["BRONZE", "GOLD", "WHALE"]), // Berdasarkan volume hold
});

export const OrderBookSchema = z.object({
  price: z.string(),    // Price Level
  quantity: z.string(), // Total quantity at this price
  side: z.enum(["BID", "ASK"]),
});
```
```
```

---

## 4. AI Agent Analysis Schema
Struktur data untuk laporan analisis token dari Eliza OS.
```typescript
export const TokenAnalysisSchema = z.object({
  score: z.number().min(0).max(100),
  confidence: z.number().min(0).max(1),
  reasoning: z.array(z.string()),
  verdict: z.enum(['BUY', 'HOLD', 'SCAM']),
  timestamp: z.date(),
});

export type TokenAnalysis = z.infer<typeof TokenAnalysisSchema>;
```

## 7. Gamification & Progression (ML-Style)
Schema untuk sistem peringkat, XP, dan hadiah musiman.
```typescript
export const RankTierSchema = z.enum([
  "WARRIOR", "ELITE", "MASTER", "GRANDMASTER", "EPIC", "LEGEND", "MYTHIC"
]);

export const GamificationProfileSchema = z.object({
  userId: z.string().uuid(),
  level: z.number().int().min(1).default(1),
  currentXp: z.string(), // BigInt
  nextLevelXp: z.string(),
  highestRank: RankTierSchema,
  totalSeasonsPlayed: z.number().int().default(0),

  // 25/25/20/20/10 Pillars Metrics (Ecosystem Pool)
  warriorMetrics: z.object({
    totalVolume: z.string(),
    tradeCount: z.number(),
  }),
  strategistMetrics: z.object({
    netPnl: z.string(),
    winRate: z.number(),
  }),
  supportMetrics: z.object({
    totalStakedAivo: z.string(),
    stakingDurationDays: z.number(),
  }),
  summonerMetrics: z.object({
    creatorScore: z.number(),
    tokensCreatedCount: z.number(),
  }),
});

export const SeasonParticipantSchema = z.object({
  id: z.string().uuid(),
  seasonId: z.string().uuid(),
  userId: z.string().uuid(),
  currentRank: RankTierSchema,
  stars: z.number().int().min(0).max(5).default(0),
  mythicPoints: z.number().int().default(0),
  protectionPoints: z.number().int().default(0),
  winStreak: z.number().int().default(0),
  netPnlMonad: z.string(), // BigInt
  wrsScore: z.number().describe("Weighted Reward Score for Ecosystem Pool"),
});
```

### H. Platform Settings (The Mean Rule)
Schema untuk sinkronisasi parameter ekonomi yang dapat disesuaikan.
```typescript
export const PlatformSettingSchema = z.object({
  key: z.string().describe("SUMMON_FEE, TRADING_FEE, GRADUATION_THRESHOLD, LIQUIDATION_SPLIT"),
  value: z.string().describe("Value in raw units (BPS or Wei)"),
  updatedAt: z.date(),
});
```

---

## 8. Hubungan dengan Drizzle ORM
Meskipun kita menggunakan Drizzle untuk skema database, kita akan menggunakan **`drizzle-zod`** untuk secara otomatis menghasilkan schema validasi dari tabel database, namun tetap memelihara kustomisasi manual untuk field-field sensitif seperti `walletAddress`.

---

> [!TIP]
> **Type Safety Advantage**: Dengan Zod, Next.js Frontend dapat berbagi tipe yang sama dengan Elysia Backend secara otomatis melalui paket `shared/` dalam monorepo kita. Ini menghilangkan bug "undefined is not a function" saat komunikasi data.

---

> [!NOTE]
> **Next steps**: Semua fondasi dokumen (Technical, AI, DB, Tokenomics, UI/UX, Zod) telah lengkap. Apakah ada bagian lain, atau kita lanjut ke pembuatan **Folder Structure**? (apps/ web, apps/ api, dll).
