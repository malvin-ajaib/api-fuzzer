import { afterAll, beforeAll, describe, it } from "bun:test";
import { sleep } from "bun";
import fc, { VerbosityLevel } from "fast-check";
import { exchangeTradesRequestArbitrary } from "@schemas/coin_matching_engine/websocket/public/exchange_trades.schema";

let ws: WebSocket;

describe("Exchange Trades Event Stream Fuzzer", async () => {

    beforeAll(() => {
        ws = new WebSocket(`${process.env.COIN_ME_WS_URL}`);
    });

    afterAll(() => {
        ws.close();
    });

    it("should comply using exchange trades data from fuzzer", async () => {
        await fc.assert(
            fc.asyncProperty(
                exchangeTradesRequestArbitrary,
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