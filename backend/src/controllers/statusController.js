const Status = require('../models/Status');
const User = require('../models/User');
const logger = require('../config/logger');

/**
 * Post status
 */
const postStatus = async (req, res) => {
  try {
    const { type, content, mediaUrl, backgroundColor, font } = req.body;

    // Set expiry to 24 hours from now
    const expiresAt = new Date(Date.now() + 24 * 60 * 60 * 1000);

    const status = await Status.create({
      userId: req.userId,
      type,
      content,
      mediaUrl,
      backgroundColor,
      font,
      expiresAt,
    });

    const populatedStatus = await Status.findById(status._id)
      .populate('userId', 'name avatar');

    res.status(201).json({
      success: true,
      message: 'Status posted successfully',
      data: { status: populatedStatus },
    });
  } catch (error) {
    logger.error('Post status error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to post status',
    });
  }
};

/**
 * Get statuses from contacts
 */
const getStatuses = async (req, res) => {
  try {
    // Get current user's contacts
    const user = await User.findById(req.userId).select('contacts');
    const contactIds = user.contacts || [];

    // Include own status
    const userIds = [req.userId, ...contactIds];

    // Get active statuses (not expired)
    const statuses = await Status.find({
      userId: { $in: userIds },
      expiresAt: { $gt: new Date() },
    })
      .populate('userId', 'name avatar')
      .sort({ createdAt: -1 });

    // Group by user
    const groupedStatuses = {};
    statuses.forEach(status => {
      const userId = status.userId._id.toString();
      if (!groupedStatuses[userId]) {
        groupedStatuses[userId] = {
          user: status.userId,
          statuses: [],
        };
      }
      groupedStatuses[userId].statuses.push(status);
    });

    res.json({
      success: true,
      data: {
        statuses: Object.values(groupedStatuses),
      },
    });
  } catch (error) {
    logger.error('Get statuses error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to get statuses',
    });
  }
};

/**
 * View status
 */
const viewStatus = async (req, res) => {
  try {
    const { id } = req.params;

    const status = await Status.findById(id);

    if (!status) {
      return res.status(404).json({
        success: false,
        message: 'Status not found',
      });
    }

    // Add to viewed list if not already viewed
    const alreadyViewed = status.viewedBy.some(
      v => v.userId.toString() === req.userId
    );

    if (!alreadyViewed) {
      status.viewedBy.push({
        userId: req.userId,
        viewedAt: Date.now(),
      });
      await status.save();
    }

    res.json({
      success: true,
      message: 'Status viewed',
    });
  } catch (error) {
    logger.error('View status error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to view status',
    });
  }
};

/**
 * Get status viewers
 */
const getStatusViewers = async (req, res) => {
  try {
    const { id } = req.params;

    const status = await Status.findOne({
      _id: id,
      userId: req.userId,
    }).populate('viewedBy.userId', 'name avatar');

    if (!status) {
      return res.status(404).json({
        success: false,
        message: 'Status not found',
      });
    }

    res.json({
      success: true,
      data: {
        viewers: status.viewedBy,
      },
    });
  } catch (error) {
    logger.error('Get status viewers error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to get viewers',
    });
  }
};

/**
 * Delete status
 */
const deleteStatus = async (req, res) => {
  try {
    const { id } = req.params;

    const status = await Status.findOneAndDelete({
      _id: id,
      userId: req.userId,
    });

    if (!status) {
      return res.status(404).json({
        success: false,
        message: 'Status not found',
      });
    }

    res.json({
      success: true,
      message: 'Status deleted successfully',
    });
  } catch (error) {
    logger.error('Delete status error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to delete status',
    });
  }
};

module.exports = {
  postStatus,
  getStatuses,
  viewStatus,
  getStatusViewers,
  deleteStatus,
};
