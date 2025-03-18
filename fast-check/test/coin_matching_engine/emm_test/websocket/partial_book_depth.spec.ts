import { afterAll, beforeAll, describe, it } from "bun:test";
import { sleep } from "bun";
import fc, { VerbosityLevel } from "fast-check";
import { partialBookDepthRequestArbitrary } from "@schemas/coin_matching_engine/websocket/public/partial_book_depth.schema";

let ws: WebSocket;

describe("Partial Book Depth Event Stream Fuzzer", async () => {

    beforeAll(() => {
        ws = new WebSocket(`${process.env.COIN_ME_WS_URL}`);
    });

    afterAll(() => {
        ws.close();
    });

    it("should comply using partial book depth data from fuzzer", async () => {
        await fc.assert(
            fc.asyncProperty(
                partialBookDepthRequestArbitrary,
                async (data) => {
                    ws.send(JSON.stringify(data));
                    ws.onerror = (error) => {
                        console.error(error);
                    }

                    ws.onmessage = (message) => {
                        console.log(message.data);
                    }
                    await sleep(1000);
                }
            ),
            { verbose: VerbosityLevel.VeryVerbose },
        );
    })
});