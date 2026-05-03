const express = require('express');
const crypto = require('crypto');
const router = express.Router();

/**
 * Generate ZegoCloud authentication token
 * POST /api/zego/token
 * Body: { userId: string, roomId: string }
 */
router.post('/token', (req, res) => {
  try {
    const { userId, roomId } = req.body;

    if (!userId || !roomId) {
      return res.status(400).json({
        success: false,
        message: 'userId and roomId are required',
      });
    }

    const appId = parseInt(process.env.ZEGOCLOUD_APP_ID);
    const serverSecret = process.env.ZEGOCLOUD_SERVER_SECRET;

    if (!appId || !serverSecret) {
      return res.status(500).json({
        success: false,
        message: 'ZegoCloud credentials not configured',
      });
    }

    // Generate token
    const token = generateZegoToken(appId, serverSecret, userId);

    res.json({
      success: true,
      data: {
        token,
        appId,
        userId,
        roomId,
        expiresIn: 7200, // 2 hours
      },
    });
  } catch (error) {
    console.error('Error generating Zego token:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to generate token',
      error: error.message,
    });
  }
});

/**
 * Generate ZegoCloud token using HMAC-SHA256
 */
function generateZegoToken(appId, serverSecret, userId) {
  const timestamp = Math.floor(Date.now() / 1000);
  const nonce = Math.floor(Math.random() * 2147483647);
  const expire = timestamp + 7200; // 2 hours validity

  // Create payload
  const payload = {
    app_id: appId,
    user_id: userId,
    nonce: nonce,
    ctime: timestamp,
    expire: expire,
  };

  // Convert payload to JSON
  const payloadJson = JSON.stringify(payload);

  // Generate HMAC-SHA256 signature
  const hmac = crypto.createHmac('sha256', serverSecret);
  hmac.update(payloadJson);
  const signature = hmac.digest('hex');

  // Create final token structure
  const tokenData = {
    signature: signature,
    payload: payloadJson,
  };

  // Encode to base64 with "04" prefix
  const tokenString = JSON.stringify(tokenData);
  const base64Token = Buffer.from(tokenString).toString('base64');

  return '04' + base64Token;
}

module.exports = router;
