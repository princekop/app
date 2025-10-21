const Chat = require('../models/Chat');
const Message = require('../models/Message');
const User = require('../models/User');
const logger = require('../config/logger');

/**
 * Get all chats for current user
 */
const getChats = async (req, res) => {
  try {
    const chats = await Chat.find({
      participants: req.userId,
    })
      .populate('participants', 'name avatar about lastSeen isOnline')
      .populate('lastMessage')
      .sort({ lastMessageAt: -1 });

    res.json({
      success: true,
      data: { chats },
    });
  } catch (error) {
    logger.error('Get chats error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to get chats',
    });
  }
};

/**
 * Get or create chat
 */
const getOrCreateChat = async (req, res) => {
  try {
    const { receiverId } = req.body;

    if (receiverId === req.userId) {
      return res.status(400).json({
        success: false,
        message: 'Cannot chat with yourself',
      });
    }

    // Check if chat exists
    let chat = await Chat.findOne({
      type: 'private',
      participants: { $all: [req.userId, receiverId] },
    }).populate('participants', 'name avatar about lastSeen isOnline');

    if (!chat) {
      // Create new chat
      chat = await Chat.create({
        type: 'private',
        participants: [req.userId, receiverId],
      });

      chat = await chat.populate('participants', 'name avatar about lastSeen isOnline');
    }

    res.json({
      success: true,
      data: { chat },
    });
  } catch (error) {
    logger.error('Get or create chat error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to get chat',
    });
  }
};

/**
 * Get messages from a chat
 */
const getMessages = async (req, res) => {
  try {
    const { id } = req.params;
    const { page = 1, limit = 50 } = req.query;

    // Verify user is participant
    const chat = await Chat.findById(id);
    if (!chat || !chat.participants.includes(req.userId)) {
      return res.status(404).json({
        success: false,
        message: 'Chat not found',
      });
    }

    const messages = await Message.find({
      chatId: id,
      deletedFor: { $ne: req.userId },
    })
      .populate('senderId', 'name avatar')
      .sort({ createdAt: -1 })
      .skip((page - 1) * limit)
      .limit(parseInt(limit));

    const total = await Message.countDocuments({
      chatId: id,
      deletedFor: { $ne: req.userId },
    });

    res.json({
      success: true,
      data: {
        messages: messages.reverse(),
        pagination: {
          page: parseInt(page),
          limit: parseInt(limit),
          total,
          pages: Math.ceil(total / limit),
        },
      },
    });
  } catch (error) {
    logger.error('Get messages error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to get messages',
    });
  }
};

/**
 * Send message (REST fallback)
 */
const sendMessage = async (req, res) => {
  try {
    const { chatId, receiverId, type, content, mediaUrl, replyTo } = req.body;

    let chat;

    if (chatId) {
      chat = await Chat.findById(chatId);
    } else if (receiverId) {
      // Create or get chat
      chat = await Chat.findOne({
        type: 'private',
        participants: { $all: [req.userId, receiverId] },
      });

      if (!chat) {
        chat = await Chat.create({
          type: 'private',
          participants: [req.userId, receiverId],
        });
      }
    }

    if (!chat) {
      return res.status(404).json({
        success: false,
        message: 'Chat not found',
      });
    }

    // Create message
    const message = await Message.create({
      chatId: chat._id,
      senderId: req.userId,
      type,
      content,
      mediaUrl,
      replyTo,
      status: 'sent',
    });

    // Update chat
    chat.lastMessage = message._id;
    chat.lastMessageAt = Date.now();
    await chat.save();

    const populatedMessage = await Message.findById(message._id)
      .populate('senderId', 'name avatar');

    res.json({
      success: true,
      data: { message: populatedMessage },
    });
  } catch (error) {
    logger.error('Send message error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to send message',
    });
  }
};

/**
 * Update message status
 */
const updateMessageStatus = async (req, res) => {
  try {
    const { messageId } = req.params;
    const { status } = req.body;

    const message = await Message.findById(messageId);

    if (!message) {
      return res.status(404).json({
        success: false,
        message: 'Message not found',
      });
    }

    message.status = status;

    if (status === 'delivered') {
      message.deliveredTo.push({
        userId: req.userId,
        deliveredAt: Date.now(),
      });
    } else if (status === 'read') {
      message.readBy.push({
        userId: req.userId,
        readAt: Date.now(),
      });
    }

    await message.save();

    res.json({
      success: true,
      data: { message },
    });
  } catch (error) {
    logger.error('Update message status error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to update status',
    });
  }
};

/**
 * Delete message
 */
const deleteMessage = async (req, res) => {
  try {
    const { messageId } = req.params;
    const { deleteForEveryone } = req.body;

    const message = await Message.findById(messageId);

    if (!message) {
      return res.status(404).json({
        success: false,
        message: 'Message not found',
      });
    }

    if (deleteForEveryone && message.senderId.toString() === req.userId) {
      message.isDeleted = true;
      message.content = 'This message was deleted';
    } else {
      message.deletedFor.push(req.userId);
    }

    await message.save();

    res.json({
      success: true,
      message: 'Message deleted successfully',
    });
  } catch (error) {
    logger.error('Delete message error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to delete message',
    });
  }
};

/**
 * Delete chat
 */
const deleteChat = async (req, res) => {
  try {
    const { id } = req.params;

    const chat = await Chat.findById(id);

    if (!chat || !chat.participants.includes(req.userId)) {
      return res.status(404).json({
        success: false,
        message: 'Chat not found',
      });
    }

    // Mark all messages as deleted for this user
    await Message.updateMany(
      { chatId: id },
      { $addToSet: { deletedFor: req.userId } }
    );

    res.json({
      success: true,
      message: 'Chat deleted successfully',
    });
  } catch (error) {
    logger.error('Delete chat error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to delete chat',
    });
  }
};

module.exports = {
  getChats,
  getOrCreateChat,
  getMessages,
  sendMessage,
  updateMessageStatus,
  deleteMessage,
  deleteChat,
};
