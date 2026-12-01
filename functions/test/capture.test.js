const test = require("node:test");
const assert = require("node:assert/strict");
const { handleCaptureRequest } = require("../razorpayCapture");

test("rejects unauthenticated callers", async () => {
  const res = await handleCaptureRequest({
    method: "POST",
    authHeader: "",
    body: { paymentId: "pay_123", amountInPaise: 50000 },
    verifyIdToken: async () => ({ uid: "u1" }),
    keyId: "rzp_test",
    keySecret: "secret",
  });
  assert.equal(res.status, 401);
  assert.equal(res.json.captured, false);
});

test("captures payment via Razorpay Basic auth when Firebase token is valid", async () => {
  let calledUrl = "";
  let calledAuth = "";
  const res = await handleCaptureRequest({
    method: "POST",
    authHeader: "Bearer valid_firebase_token",
    body: { paymentId: "pay_abc", amountInPaise: 740000, currency: "INR" },
    verifyIdToken: async (tok) => {
      assert.equal(tok, "valid_firebase_token");
      return { uid: "u1" };
    },
    keyId: "rzp_key",
    keySecret: "rzp_sec",
    fetchFn: async (url, init) => {
      calledUrl = url;
      calledAuth = init.headers.Authorization;
      return { ok: true, status: 200, json: async () => ({ status: "captured" }) };
    },
  });

  assert.equal(res.status, 200);
  assert.equal(res.json.captured, true);
  assert.equal(calledUrl, "https://api.razorpay.com/v1/payments/pay_abc/capture");
  assert.ok(calledAuth.startsWith("Basic "));
});

test("treats already-captured Razorpay response as captured", async () => {
  const res = await handleCaptureRequest({
    method: "POST",
    authHeader: "Bearer valid_firebase_token",
    body: { paymentId: "pay_abc", amountInPaise: 740000 },
    verifyIdToken: async () => ({ uid: "u1" }),
    keyId: "rzp_key",
    keySecret: "rzp_sec",
    fetchFn: async () => ({
      ok: false,
      status: 400,
      json: async () => ({
        error: {
          code: "BAD_REQUEST_ERROR",
          description: "This payment has already been captured",
        },
      }),
    }),
  });

  assert.equal(res.status, 200);
  assert.equal(res.json.captured, true);
});
