const express = require('express');
const router = express.Router();
const { protect } = require('../middleware/auth.middleware');

// All routes require authentication
router.use(protect);

// Placeholder - implement as needed
router.get('/profile', (req, res) => {
  res.json({ success: true, user: req.user });
});

module.exports = router;
