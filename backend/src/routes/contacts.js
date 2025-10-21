const express = require('express');
const router = express.Router();
const User = require('../models/User');
const { authenticate } = require('../middleware/auth');

/**
 * 📇 Contact Sync Routes
 */

// Sync contacts - check which phone numbers are registered on Zingo
router.post('/sync', authenticate, async (req, res) => {
  try {
    const { phones } = req.body;

    if (!phones || !Array.isArray(phones)) {
      return res.status(400).json({
        success: false,
        message: 'Phone numbers array required'
      });
    }

    // Find users with matching phone numbers
    const users = await User.find({
      phone: { $in: phones }
    }).select('_id name phone avatar online lastSeen');

    // Don't include the requesting user
    const filteredUsers = users.filter(
      user => user._id.toString() !== req.user._id.toString()
    );

    res.json({
      success: true,
      users: filteredUsers,
      count: filteredUsers.length
    });
  } catch (error) {
    console.error('Contact sync error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to sync contacts'
    });
  }
});

// Get contact by phone number
router.get('/find/:phone', authenticate, async (req, res) => {
  try {
    const { phone } = req.params;

    const user = await User.findOne({ phone })
      .select('_id name phone avatar online lastSeen');

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found'
      });
    }

    // Don't return self
    if (user._id.toString() === req.user._id.toString()) {
      return res.status(400).json({
        success: false,
        message: 'Cannot add yourself'
      });
    }

    res.json({
      success: true,
      user
    });
  } catch (error) {
    console.error('Find contact error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to find user'
    });
  }
});

module.exports = router;
