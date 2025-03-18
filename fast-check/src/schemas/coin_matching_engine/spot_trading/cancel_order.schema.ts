import { z } from "zod";
import { ZodFastCheck } from "zod-fast-check";

const CancelOrderRequestSchema = z.object({
    origClientOrderId: z.string().uuid(),
    symbol: z.enum(["BTC_USDT", "ETH_USDT"]),
    recvWindow: z.number().int().min(1000).optional(),
    timestamp: z.number().int().min(0),
});

export const cancelOrderRequestArbitrary = ZodFastCheck().inputOf(CancelOrderRequestSchema);