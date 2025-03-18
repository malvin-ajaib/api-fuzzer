import { z } from "zod";
import { ZodFastCheck } from "zod-fast-check";

const KlineSchema = z.object({
    method: z.enum(["SUBSCRIBE", "UNSUBSCRIBE"]),
    params: z.array(z.string().refine((s) => s.match(/^[\w-]+@kline_1m$/))),
    id: z.number().int(),
});

export const klineRequestArbitrary = ZodFastCheck().inputOf(KlineSchema);