const { onRequest } = require("firebase-functions/v2/https");
const { defineSecret, defineString } = require("firebase-functions/params");
const admin = require("firebase-admin");
const { handleCaptureRequest } = require("./razorpayCapture");

admin.initializeApp();

const razorpayKeyId = defineString("RAZORPAY_KEY_ID", {
  default: "rzp_live_RN5dMogKoHQRX0",
});
const razorpayKeySecret = defineSecret("RAZORPAY_KEY_SECRET");

exports.captureRazorpayPayment = onRequest(
  {
    region: "us-central1",
    cors: true,
    secrets: [razorpayKeySecret],
  },
  async (req, res) => {
    const result = await handleCaptureRequest({
      method: req.method,
      authHeader: req.headers.authorization || "",
      body: req.body,
      verifyIdToken: (token) => admin.auth().verifyIdToken(token),
      keyId: razorpayKeyId.value(),
      keySecret: razorpayKeySecret.value(),
    });
    res.status(result.status).json(result.json);
  },
);
