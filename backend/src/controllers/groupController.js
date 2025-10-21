const Chat = require('../models/Chat');
const Message = require('../models/Message');
const logger = require('../config/logger');

/**
 * Create group
 */
const createGroup = async (req, res) => {
  try {
    const { name, description, participants } = req.body;

    // Add creator to participants
    const allParticipants = [...new Set([req.userId, ...participants])];

    if (allParticipants.length < 3) {
      return res.status(400).json({
        success: false,
        message: 'Group must have at least 3 participants',
      });
    }

    const group = await Chat.create({
      type: 'group',
      name,
      description,
      participants: allParticipants,
      admins: [req.userId],
      createdBy: req.userId,
    });

    const populatedGroup = await Chat.findById(group._id)
      .populate('participants', 'name avatar about')
      .populate('admins', 'name avatar')
      .populate('createdBy', 'name avatar');

    res.status(201).json({
      success: true,
      message: 'Group created successfully',
      data: { group: populatedGroup },
    });
  } catch (error) {
    logger.error('Create group error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to create group',
    });
  }
};

/**
 * Get all groups for user
 */
const getGroups = async (req, res) => {
  try {
    const groups = await Chat.find({
      type: 'group',
      participants: req.userId,
    })
      .populate('participants', 'name avatar about lastSeen isOnline')
      .populate('admins', 'name avatar')
      .populate('createdBy', 'name avatar')
      .populate('lastMessage')
      .sort({ lastMessageAt: -1 });

    res.json({
      success: true,
      data: { groups },
    });
  } catch (error) {
    logger.error('Get groups error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to get groups',
    });
  }
};

/**
 * Get group details
 */
const getGroup = async (req, res) => {
  try {
    const { id } = req.params;

    const group = await Chat.findOne({
      _id: id,
      type: 'group',
      participants: req.userId,
    })
      .populate('participants', 'name avatar about lastSeen isOnline')
      .populate('admins', 'name avatar')
      .populate('createdBy', 'name avatar');

    if (!group) {
      return res.status(404).json({
        success: false,
        message: 'Group not found',
      });
    }

    res.json({
      success: true,
      data: { group },
    });
  } catch (error) {
    logger.error('Get group error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to get group',
    });
  }
};

/**
 * Update group info
 */
const updateGroup = async (req, res) => {
  try {
    const { id } = req.params;
    const { name, description, avatar } = req.body;

    const group = await Chat.findOne({
      _id: id,
      type: 'group',
      admins: req.userId,
    });

    if (!group) {
      return res.status(404).json({
        success: false,
        message: 'Group not found or you are not an admin',
      });
    }

    const updates = {};
    if (name) updates.name = name;
    if (description) updates.description = description;
    if (avatar) updates.avatar = avatar;

    const updatedGroup = await Chat.findByIdAndUpdate(
      id,
      { $set: updates },
      { new: true }
    )
      .populate('participants', 'name avatar about')
      .populate('admins', 'name avatar');

    res.json({
      success: true,
      message: 'Group updated successfully',
      data: { group: updatedGroup },
    });
  } catch (error) {
    logger.error('Update group error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to update group',
    });
  }
};

/**
 * Add members to group
 */
const addMembers = async (req, res) => {
  try {
    const { id } = req.params;
    const { members } = req.body;

    const group = await Chat.findOne({
      _id: id,
      type: 'group',
      admins: req.userId,
    });

    if (!group) {
      return res.status(404).json({
        success: false,
        message: 'Group not found or you are not an admin',
      });
    }

    // Add only new members
    const newMembers = members.filter(m => !group.participants.includes(m));
    
    if (newMembers.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'All members already in group',
      });
    }

    group.participants.push(...newMembers);
    await group.save();

    const updatedGroup = await Chat.findById(id)
      .populate('participants', 'name avatar about');

    res.json({
      success: true,
      message: 'Members added successfully',
      data: { group: updatedGroup },
    });
  } catch (error) {
    logger.error('Add members error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to add members',
    });
  }
};

/**
 * Remove member from group
 */
const removeMember = async (req, res) => {
  try {
    const { id, userId } = req.params;

    const group = await Chat.findOne({
      _id: id,
      type: 'group',
      admins: req.userId,
    });

    if (!group) {
      return res.status(404).json({
        success: false,
        message: 'Group not found or you are not an admin',
      });
    }

    // Cannot remove creator
    if (group.createdBy.toString() === userId) {
      return res.status(400).json({
        success: false,
        message: 'Cannot remove group creator',
      });
    }

    group.participants = group.participants.filter(p => p.toString() !== userId);
    group.admins = group.admins.filter(a => a.toString() !== userId);
    await group.save();

    res.json({
      success: true,
      message: 'Member removed successfully',
    });
  } catch (error) {
    logger.error('Remove member error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to remove member',
    });
  }
};

/**
 * Leave group
 */
const leaveGroup = async (req, res) => {
  try {
    const { id } = req.params;

    const group = await Chat.findOne({
      _id: id,
      type: 'group',
      participants: req.userId,
    });

    if (!group) {
      return res.status(404).json({
        success: false,
        message: 'Group not found',
      });
    }

    // If creator leaving, transfer ownership
    if (group.createdBy.toString() === req.userId) {
      const otherAdmins = group.admins.filter(a => a.toString() !== req.userId);
      if (otherAdmins.length > 0) {
        group.createdBy = otherAdmins[0];
      } else {
        const otherParticipants = group.participants.filter(p => p.toString() !== req.userId);
        if (otherParticipants.length > 0) {
          group.createdBy = otherParticipants[0];
          group.admins.push(otherParticipants[0]);
        }
      }
    }

    group.participants = group.participants.filter(p => p.toString() !== req.userId);
    group.admins = group.admins.filter(a => a.toString() !== req.userId);

    if (group.participants.length === 0) {
      await Chat.findByIdAndDelete(id);
    } else {
      await group.save();
    }

    res.json({
      success: true,
      message: 'Left group successfully',
    });
  } catch (error) {
    logger.error('Leave group error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to leave group',
    });
  }
};

/**
 * Make admin
 */
const makeAdmin = async (req, res) => {
  try {
    const { id, userId } = req.params;

    const group = await Chat.findOne({
      _id: id,
      type: 'group',
      admins: req.userId,
    });

    if (!group) {
      return res.status(404).json({
        success: false,
        message: 'Group not found or you are not an admin',
      });
    }

    if (!group.participants.includes(userId)) {
      return res.status(400).json({
        success: false,
        message: 'User is not a member of this group',
      });
    }

    if (group.admins.includes(userId)) {
      return res.status(400).json({
        success: false,
        message: 'User is already an admin',
      });
    }

    group.admins.push(userId);
    await group.save();

    res.json({
      success: true,
      message: 'User promoted to admin',
    });
  } catch (error) {
    logger.error('Make admin error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to make admin',
    });
  }
};

module.exports = {
  createGroup,
  getGroups,
  getGroup,
  updateGroup,
  addMembers,
  removeMember,
  leaveGroup,
  makeAdmin,
};
