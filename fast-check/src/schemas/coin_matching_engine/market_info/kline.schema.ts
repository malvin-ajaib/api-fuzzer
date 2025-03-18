import { z } from "zod";
import { ZodFastCheck } from "zod-fast-check";

export const KlineRequestSchema = z.object({
    symbol: z.enum(["BTC_USDT", "ETH_USDT"]),
    interval: z.enum(["1m", "15m", "1h", "4h", "1d", "1w"]),
    startTime: z.number().optional(),
    endTime: z.number().optional(),
    limit: z.number().int().max(1000).optional()
});

export const klineRequestArbitrary = ZodFastCheck().inputOf(KlineRequestSchema);
