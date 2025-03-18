import { z } from "zod";
import { ZodFastCheck } from "zod-fast-check";

const ExchangeTradesSchema = z.object({
    method: z.enum(["SUBSCRIBE", "UNSUBSCRIBE"]),
    params: z.array(z.string().refine((s) => s.match(/^[\w-]+@aggTrade$/))),
    id: z.number().int(),
});

export const exchangeTradesRequestArbitrary = ZodFastCheck().inputOf(ExchangeTradesSchema);