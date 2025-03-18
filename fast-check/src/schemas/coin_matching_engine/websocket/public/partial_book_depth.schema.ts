import { z } from "zod";
import { ZodFastCheck } from "zod-fast-check";

const PartialBookDepthSchema = z.object({
    method: z.enum(["SUBSCRIBE", "UNSUBSCRIBE"]),
    params: z.array(z.string().refine((s) => s.match(/^[\w-]+@depth$/))),
    id: z.number().int(),
});

export const partialBookDepthRequestArbitrary = ZodFastCheck().inputOf(PartialBookDepthSchema);