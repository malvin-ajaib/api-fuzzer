import { z } from "zod";
import { ZodFastCheck } from "zod-fast-check";

const SubscribeSchema = z.object({
    method: z.enum(["SUBSCRIBE", "UNSUBSCRIBE"]),
    params: z.array(z.string().refine((s) => s.match(/^[\w-]+@aggTrade|@depth$/))),
    id: z.number().int(),
});

export const subscribeRequestArbitrary = ZodFastCheck().inputOf(SubscribeSchema);


const GetLiveSubscriptionsSchema = z.object({
    method: z.literal("GET_LIVE_SUBSCRIPTIONS"),
    id: z.number().int(),
});

export const getLiveSubscriptionsRequestArbitrary = ZodFastCheck().inputOf(GetLiveSubscriptionsSchema);