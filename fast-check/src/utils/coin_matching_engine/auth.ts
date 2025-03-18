import { fetch } from "bun";

export const getWSListenKey = async () => {
    const response = await fetch(`${process.env.API_URL}/api/v1/listen-key`, {
        method: "POST",
        headers: {
            "Content-Type": "application/json",
            "User-Agent": "Android-999",
            "x-ht-ver-id": "9ecb52a09879f448bc19c153bae112e25ed6bc671452d297039195059cf5916f093a608f10cd6c23d04c39394360965de74c35da15284cd830c829234b19f816",
            "X-Product": "STOCK-MF",
            "x-platform": "ANDROID",
            "X-DEVICE-SIGNATURE": "bossbassignature"
        },
    });

    const body = await response.json();
    return body.listen_key;
}

export const extendWSListenKey = async (listenKey: string) => {
    const response = await fetch(`${process.env.API_URL}/api/v1/listen-key`, {
        method: "PUT",
        headers: {
            "Content-Type": "application/json",
            "User-Agent": "Android-999",
            "x-ht-ver-id": "9ecb52a09879f448bc19c153bae112e25ed6bc671452d297039195059cf5916f093a608f10cd6c23d04c39394360965de74c35da15284cd830c829234b19f816",
            "X-Product": "STOCK-MF",
            "x-platform": "ANDROID",
            "X-DEVICE-SIGNATURE": "bossbassignature"
        },
        body: JSON.stringify({
            listen_key: listenKey,
        })
    });

    const body = await response.json();
    return body.listen_key;
}

export const closeWSListenKey = async (listenKey: string) => {
    const response = await fetch(`${process.env.API_URL}/api/v1/listen-key`, {
        method: "DELETE",
        headers: {
            "Content-Type": "application/json",
            "User-Agent": "Android-999",
            "x-ht-ver-id": "9ecb52a09879f448bc19c153bae112e25ed6bc671452d297039195059cf5916f093a608f10cd6c23d04c39394360965de74c35da15284cd830c829234b19f816",
            "X-Product": "STOCK-MF",
            "x-platform": "ANDROID",
            "X-DEVICE-SIGNATURE": "bossbassignature"
        },
        body: JSON.stringify({
            listen_key: listenKey,
        })
    });

    const body = await response.json();
    return body.listen_key;
}