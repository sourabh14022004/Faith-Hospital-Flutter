/**
 * Pure Razorpay capture handler extracted for unit testing and Cloud Function reuse.
 */
async function handleCaptureRequest({
  method,
  authHeader,
  body,
  verifyIdToken,
  keyId,
  keySecret,
  fetchFn = fetch,
}) {
  if (method !== "POST") {
    return { status: 405, json: { captured: false, errorMessage: "Method not allowed" } };
  }

  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return { status: 401, json: { captured: false, errorMessage: "Missing Firebase auth token" } };
  }

  const idToken = authHeader.slice("Bearer ".length).trim();
  if (!idToken) {
    return { status: 401, json: { captured: false, errorMessage: "Empty Firebase auth token" } };
  }

  try {
    await verifyIdToken(idToken);
  } catch (_) {
    return { status: 401, json: { captured: false, errorMessage: "Invalid Firebase auth token" } };
  }

  const paymentId = typeof body?.paymentId === "string" ? body.paymentId.trim() : "";
  const amountInPaise = Number(body?.amountInPaise);
  const currency = typeof body?.currency === "string" && body.currency.trim()
    ? body.currency.trim()
    : "INR";

  if (!paymentId || !Number.isInteger(amountInPaise) || amountInPaise <= 0) {
    return {
      status: 400,
      json: { captured: false, errorMessage: "Invalid paymentId or amountInPaise" },
    };
  }

  if (!keyId || !keySecret) {
    return {
      status: 500,
      json: { captured: false, errorMessage: "Razorpay credentials not configured" },
    };
  }

  const creds = Buffer.from(`${keyId}:${keySecret}`).toString("base64");
  const rzpRes = await fetchFn(
    `https://api.razorpay.com/v1/payments/${encodeURIComponent(paymentId)}/capture`,
    {
      method: "POST",
      headers: {
        Authorization: `Basic ${creds}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({ amount: amountInPaise, currency }),
    },
  );

  if (rzpRes.ok) {
    return { status: 200, json: { captured: true } };
  }

  let errBody = null;
  try {
    errBody = await rzpRes.json();
  } catch (_) {}

  const errCode = errBody?.error?.code || "";
  const errDesc = (errBody?.error?.description || "").toString();
  if (
    errCode === "BAD_REQUEST_ERROR" &&
    errDesc.toLowerCase().includes("already been captured")
  ) {
    return { status: 200, json: { captured: true } };
  }

  return {
    status: rzpRes.status || 502,
    json: {
      captured: false,
      errorMessage: errDesc || `Capture failed with status ${rzpRes.status}`,
    },
  };
}

module.exports = { handleCaptureRequest };
