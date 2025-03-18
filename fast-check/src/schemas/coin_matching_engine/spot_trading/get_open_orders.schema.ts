import { z } from "zod";
import { ZodFastCheck } from "zod-fast-check";

const GetOpenOrdersSchema = z.object({
    symbol: z.enum(["BTC_USDT", "ETH_USDT"]),
    recvWindow: z.number().int().min(1000).optional(),
    timestamp: z.number().int().min(0),
});

export const getOpenOrdersRequestArbitrary = ZodFastCheck().inputOf(GetOpenOrdersSchema);