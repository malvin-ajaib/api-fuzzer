import { z } from "zod";
import { ZodFastCheck } from "zod-fast-check";

const CreateNewOrderSharedSchema = z.object({
    symbol: z.enum(["BTC_USDT", "ETH_USDT"]),
    side: z.enum(["BUY", "SELL"]),
    newClientOrderId: z.string().uuid(),
    selfTradePreventionMode: z.enum(["EXPIRE_MAKER", "EXPIRE_TAKER", "EXPIRE_BOTH", "NONE"]),
    timeInForce: z.literal("GTC"),
    recvWindow: z.number().int().min(1000).optional(),
    timestamp: z.number().int().min(0),
});

export const CreateNewMarketOrderRequestSchema = CreateNewOrderSharedSchema.extend({
    type: z.literal("MARKET"),
    quoteOrderQty: z.number(),
});

export const CreateNewLimitOrderRequestSchema = CreateNewOrderSharedSchema.extend({
    type: z.literal("LIMIT"),
    price: z.number(),
    quantity: z.number(),
});

export const createNewMarketOrderRequestArbitrary = ZodFastCheck().inputOf(CreateNewMarketOrderRequestSchema);
export const createNewLimitOrderRequestArbitrary = ZodFastCheck().inputOf(CreateNewLimitOrderRequestSchema);
