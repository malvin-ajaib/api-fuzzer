import { z } from "zod";
import { ZodFastCheck } from "zod-fast-check";

const GetAllOrdersSchema = z.object({
    symbol: z.enum(["BTC_USDT", "ETH_USDT"]).optional(),
    startTime: z.number().int().min(0).optional(),
    endTime: z.number().int().min(0).optional(),
    limit: z.number().int().min(1).max(1000).optional(),
    recvWindow: z.number().int().min(1000).optional(),
    timestamp: z.number().int().min(0),
});

export const getAllOrdersArbitrary = ZodFastCheck().inputOf(GetAllOrdersSchema);