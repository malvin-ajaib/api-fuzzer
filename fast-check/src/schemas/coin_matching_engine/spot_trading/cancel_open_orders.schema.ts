import { z } from "zod";
import { ZodFastCheck } from "zod-fast-check";

const CancelOpenOrdersSchema = z.object({
    symbol: z.enum(["BTC_USDT", "ETH_USDT"]),
    recvWindow: z.number().int().min(1000).optional(),
    timestamp: z.number().int().min(0),
});

export const cancelOpenOrdersRequestArbitrary = ZodFastCheck().inputOf(CancelOpenOrdersSchema);