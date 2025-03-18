import { z } from "zod";
import { ZodFastCheck } from "zod-fast-check";

const GetTradesSchema = z.object({
    symbol: z.enum(["BTC_USDT", "ETH_USDT"]),
    orderId: z.string().uuid(),
    recvWindow: z.number().int().min(1000).optional(),
    timestamp: z.number().int().min(0),
});

export const getTradesRequestArbitrary = ZodFastCheck().inputOf(GetTradesSchema);