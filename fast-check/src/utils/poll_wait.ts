import { sleep } from "bun";
    
    
export async function pollWait(fn: Function, fnCondition: Function, ms: number = 3000, maxRetry = 10): Promise<Response> {
    const MAX_RETRY_COUNT = maxRetry;

    let retryCount = 0;
    let result;

    while (retryCount < MAX_RETRY_COUNT) {

        result = await fn();

        retryCount += 1;

        if (fnCondition(result)) {
            break;
        }

        await sleep(ms);

        if (result.request) {
            console.log(`\nRetry count: ${retryCount} for url ${result.request.url}`);
        } else {
            console.log(`Retry count: ${retryCount}, result: \n\n${JSON.stringify(result)}\n`);
        }
    }

    return result;
}