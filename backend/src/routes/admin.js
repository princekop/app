const express = require('express');
const router = express.Router();
const User = require('../models/User');
const OTP = require('../models/OTP');
const Chat = require('../models/Chat');
const Message = require('../models/Message');

/**
 * 🔧 ADMIN ROUTES - FOR TESTING ONLY
 * REMOVE IN PRODUCTION!
 */

// Clear all test data
router.delete('/clear-all', async (req, res) => {
  try {
    // Delete all users
    await User.deleteMany({});
    
    // Delete all OTPs
    await OTP.deleteMany({});
    
    // Delete all chats
    await Chat.deleteMany({});
    
    // Delete all messages
    await Message.deleteMany({});
    
    res.json({
      success: true,
      message: 'All test data cleared! 🧹',
    });
  } catch (error) {
    console.error('Clear data error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to clear data',
    });
  }
});

// Delete specific user by phone
router.delete('/user/:phone', async (req, res) => {
  try {
    const { phone } = req.params;
    
    const result = await User.deleteOne({ phone });
    
    if (result.deletedCount > 0) {
      res.json({
        success: true,
        message: `User ${phone} deleted`,
      });
    } else {
      res.status(404).json({
        success: false,
        message: 'User not found',
      });
    }
  } catch (error) {
    console.error('Delete user error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to delete user',
    });
  }
});

// List all users
router.get('/users', async (req, res) => {
  try {
    const users = await User.find({}).select('phone name createdAt');
    
    res.json({
      success: true,
      users,
      count: users.length,
    });
  } catch (error) {
    console.error('List users error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to list users',
    });
  }
});

module.exports = router;
