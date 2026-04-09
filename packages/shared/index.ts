import { z } from "zod";

/**
 * SECTION 1: CORE TRADING SCHEMAS
 */

export const SummonTokenSchema = z.object({
  name: z.string().min(1).max(32),
  symbol: z.string().min(1).max(8),
  description: z.string().max(1000),
  imageIpfsHash: z.string(),
  initialLiquidityMon: z.string().describe("BigInt string"),
  creatorAddress: z.string().regex(/^0x[a-fA-F0-9]{40}$/),
});

export const TradeActionSchema = z.object({
  tokenId: z.string().uuid(),
  userAddress: z.string(),
  side: z.enum(["BUY", "SELL"]),
  amountMon: z.string(),
  minAmountOut: z.string(),
  timestamp: z.number(),
});

/**
 * SECTION 2: CHARTING & ANALYTICS
 */

export const CandleSchema = z.object({
  t: z.number().describe("Timestamp"),
  o: z.number().describe("Open"),
  h: z.number().describe("High"),
  l: z.number().describe("Low"),
  c: z.number().describe("Close"),
  v: z.number().describe("Volume"),
});

/**
 * SECTION 3: GAMIFICATION (ML-STYLE)
 */

export const RankTierSchema = z.enum([
  "WARRIOR", "ELITE", "MASTER", "GRANDMASTER", "EPIC", "LEGEND", "MYTHIC"
]);

export const GamificationProfileSchema = z.object({
  userId: z.string().uuid(),
  level: z.number().int().min(1).default(1),
  currentXp: z.string(),
  highestRank: RankTierSchema,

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

export type SummonToken = z.infer<typeof SummonTokenSchema>;
export type TradeAction = z.infer<typeof TradeActionSchema>;
export type Candle = z.infer<typeof CandleSchema>;
export type RankTier = z.infer<typeof RankTierSchema>;
export type GamificationProfile = z.infer<typeof GamificationProfileSchema>;