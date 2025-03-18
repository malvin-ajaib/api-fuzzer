import { fetch } from "bun";
import { describe, it } from "bun:test";
import fc, { VerbosityLevel } from "fast-check";
import { signupArbitrary } from '@schemas/auth/signup.schema';
import { sleep } from "bun";

describe("Sign Up Fuzzer", async () => {
    it("should comply using sign up data from fuzzer", async () => {
        await fc.assert(
            fc.asyncProperty(
                signupArbitrary,
                async (data) => {
                    const res = await fetch(`${process.env.API_URL}api/v8/signup/`, {
                        method: "POST",
                        headers: {
                            "Content-Type": "application/json",
                            "User-Agent": "Android-999",
                            "x-ht-ver-id": "9ecb52a09879f448bc19c153bae112e25ed6bc671452d297039195059cf5916f093a608f10cd6c23d04c39394360965de74c35da15284cd830c829234b19f816",
                            "X-Product": "STOCK-MF",
                            "x-platform": "ANDROID",
                            "X-DEVICE-SIGNATURE": "bossbassignature"
                        },
                        body: JSON.stringify(data),
                    });
                    if(!res.ok) {
                        console.error(`Error Response: ${res.status} ${res.statusText}`);
                        console.error(`Response Data: ${await res.text()}`);
                        console.error(`Request Data: ${JSON.stringify(data, null, 4)}`);
                    }
                    await sleep(1000);
                }
            ),
            { verbose: VerbosityLevel.VeryVerbose },
        );
    })
});