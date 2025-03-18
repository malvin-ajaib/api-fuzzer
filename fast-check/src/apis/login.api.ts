export const login = async (email?: string, password?: string, pin?: number) => {
    const loginResponse = await fetch(`${process.env.API_URL}/api/v8/login/`, {
        method: "POST",
        headers: {
            "Content-Type": "application/json",
            "User-Agent": "Android-999",
            "x-ht-ver-id": "9ecb52a09879f448bc19c153bae112e25ed6bc671452d297039195059cf5916f093a608f10cd6c23d04c39394360965de74c35da15284cd830c829234b19f816",
            "X-Product": "STOCK-MF",
            "x-platform": "ANDROID",
            "X-DEVICE-SIGNATURE": "bossbassignature"
        },
        body: JSON.stringify({
            "email": email || process.env.DEFAULT_EMAIL,
            "password": password || process.env.DEFAULT_PASSWORD,
            "platform": "WEB"
        }),
    });

    const loginResponseBody = await loginResponse.json();
    const pinToken = loginResponseBody.pin_token;

    const validateTokenResponse = await fetch(`${process.env.API_URL}/api/v4/users/me/pin/validate`, {
        method: "POST",
        headers: {
            "Authorization": `jwt ${pinToken}`,
            "Content-Type": "application/json",
            "User-Agent": "Android-999",
            "x-ht-ver-id": "9ecb52a09879f448bc19c153bae112e25ed6bc671452d297039195059cf5916f093a608f10cd6c23d04c39394360965de74c35da15284cd830c829234b19f816",
            "X-Product": "STOCK-MF",
            "x-platform": "ANDROID",
            "X-DEVICE-SIGNATURE": "bossbassignature"
        },
        body: JSON.stringify({
            "pin_code": pin || process.env.DEFAULT_PIN,
            "purpose": "purpose"
        })
    });

    const validateTokenResponseBody = await validateTokenResponse.json();
    return validateTokenResponseBody.result.access_token;
}