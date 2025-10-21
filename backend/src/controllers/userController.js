const User = require('../models/User');
const logger = require('../config/logger');

/**
 * Search users
 */
const searchUsers = async (req, res) => {
  try {
    const { query } = req.query;

    if (!query) {
      return res.status(400).json({
        success: false,
        message: 'Search query required',
      });
    }

    const users = await User.find({
      $or: [
        { name: { $regex: query, $options: 'i' } },
        { phone: { $regex: query, $options: 'i' } },
        { email: { $regex: query, $options: 'i' } },
      ],
      _id: { $ne: req.userId }, // Exclude current user
    }).select('name phone email avatar about lastSeen isOnline').limit(20);

    res.json({
      success: true,
      data: { users },
    });
  } catch (error) {
    logger.error('Search users error:', error);
    res.status(500).json({
      success: false,
      message: 'Search failed',
    });
  }
};

/**
 * Get user by ID
 */
const getUserById = async (req, res) => {
  try {
    const { id } = req.params;

    const user = await User.findById(id).select('-password');

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found',
      });
    }

    res.json({
      success: true,
      data: { user },
    });
  } catch (error) {
    logger.error('Get user error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to get user',
    });
  }
};

/**
 * Update user profile
 */
const updateProfile = async (req, res) => {
  try {
    const { name, about, avatar } = req.body;
    const updates = {};

    if (name) updates.name = name;
    if (about) updates.about = about;
    if (avatar) updates.avatar = avatar;

    const user = await User.findByIdAndUpdate(
      req.userId,
      { $set: updates },
      { new: true, runValidators: true }
    ).select('-password');

    res.json({
      success: true,
      message: 'Profile updated successfully',
      data: { user },
    });
  } catch (error) {
    logger.error('Update profile error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to update profile',
    });
  }
};

/**
 * Update online status
 */
const updateStatus = async (req, res) => {
  try {
    const { isOnline } = req.body;

    const user = await User.findByIdAndUpdate(
      req.userId,
      {
        isOnline,
        lastSeen: Date.now(),
      },
      { new: true }
    ).select('-password');

    res.json({
      success: true,
      data: { user },
    });
  } catch (error) {
    logger.error('Update status error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to update status',
    });
  }
};

/**
 * Get user contacts
 */
const getContacts = async (req, res) => {
  try {
    const user = await User.findById(req.userId)
      .populate('contacts', 'name phone email avatar about lastSeen isOnline');

    res.json({
      success: true,
      data: {
        contacts: user.contacts || [],
      },
    });
  } catch (error) {
    logger.error('Get contacts error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to get contacts',
    });
  }
};

/**
 * Add contact
 */
const addContact = async (req, res) => {
  try {
    const { contactId } = req.body;

    const user = await User.findById(req.userId);

    if (user.contacts.includes(contactId)) {
      return res.status(400).json({
        success: false,
        message: 'Contact already added',
      });
    }

    user.contacts.push(contactId);
    await user.save();

    res.json({
      success: true,
      message: 'Contact added successfully',
    });
  } catch (error) {
    logger.error('Add contact error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to add contact',
    });
  }
};

/**
 * Update encryption keys
 */
const updateKeys = async (req, res) => {
  try {
    const { publicKey, identityKey, signedPreKey, oneTimePreKeys } = req.body;

    const updates = {};
    if (publicKey) updates.publicKey = publicKey;
    if (identityKey) updates.identityKey = identityKey;
    if (signedPreKey) updates.signedPreKey = signedPreKey;
    if (oneTimePreKeys) updates.oneTimePreKeys = oneTimePreKeys;

    const user = await User.findByIdAndUpdate(
      req.userId,
      { $set: updates },
      { new: true }
    ).select('-password');

    res.json({
      success: true,
      message: 'Keys updated successfully',
      data: { user },
    });
  } catch (error) {
    logger.error('Update keys error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to update keys',
    });
  }
};

/**
 * Get user encryption keys
 */
const getUserKeys = async (req, res) => {
  try {
    const { userId } = req.params;

    const user = await User.findById(userId).select('publicKey identityKey signedPreKey oneTimePreKeys');

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found',
      });
    }

    // Remove one used one-time pre-key
    let oneTimePreKey = null;
    if (user.oneTimePreKeys && user.oneTimePreKeys.length > 0) {
      oneTimePreKey = user.oneTimePreKeys[0];
      user.oneTimePreKeys.shift();
      await user.save();
    }

    res.json({
      success: true,
      data: {
        publicKey: user.publicKey,
        identityKey: user.identityKey,
        signedPreKey: user.signedPreKey,
        oneTimePreKey,
      },
    });
  } catch (error) {
    logger.error('Get user keys error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to get keys',
    });
  }
};

module.exports = {
  searchUsers,
  getUserById,
  updateProfile,
  updateStatus,
  getContacts,
  addContact,
  updateKeys,
  getUserKeys,
};
