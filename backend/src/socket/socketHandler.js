const Chat = require('../models/Chat');
const Message = require('../models/Message');
const { setPresence, setTyping, getTypingUsers } = require('../config/redis');
const logger = require('../config/logger');

// Store socket connections
const userSockets = new Map();

/**
 * Initialize Socket.IO handlers
 */
const initializeSocket = (io) => {
  io.on('connection', (socket) => {
    const userId = socket.userId;
    logger.info(`User connected: ${userId}`);

    // Store socket connection
    if (!userSockets.has(userId)) {
      userSockets.set(userId, new Set());
    }
    userSockets.get(userId).add(socket.id);

    // Update presence
    setPresence(userId, 'online');
    socket.broadcast.emit('presence:change', {
      userId,
      status: 'online',
    });

    /**
     * Join chat rooms
     */
    socket.on('chat:join', async (chatId) => {
      socket.join(`chat:${chatId}`);
      logger.info(`User ${userId} joined chat ${chatId}`);
    });

    /**
     * Leave chat rooms
     */
    socket.on('chat:leave', (chatId) => {
      socket.leave(`chat:${chatId}`);
      logger.info(`User ${userId} left chat ${chatId}`);
    });

    /**
     * Send message
     */
    socket.on('message:send', async (data) => {
      try {
        const { chatId, type, content, mediaUrl, replyTo, encryptedContent } = data;

        // Create message
        const message = await Message.create({
          chatId,
          senderId: userId,
          type,
          content,
          mediaUrl,
          replyTo,
          encryptedContent,
          status: 'sent',
        });

        // Update chat
        const chat = await Chat.findById(chatId);
        if (chat) {
          chat.lastMessage = message._id;
          chat.lastMessageAt = Date.now();
          await chat.save();
        }

        const populatedMessage = await Message.findById(message._id)
          .populate('senderId', 'name avatar');

        // Emit to chat room
        io.to(`chat:${chatId}`).emit('message:receive', populatedMessage);

        // Send delivery confirmation to sender
        socket.emit('message:sent', {
          tempId: data.tempId,
          message: populatedMessage,
        });

        logger.info(`Message sent in chat ${chatId} by user ${userId}`);
      } catch (error) {
        logger.error('Send message error:', error);
        socket.emit('message:error', {
          tempId: data.tempId,
          error: 'Failed to send message',
        });
      }
    });

    /**
     * Update message status (delivered/read)
     */
    socket.on('message:status', async (data) => {
      try {
        const { messageId, status, chatId } = data;

        const message = await Message.findById(messageId);
        if (!message) return;

        message.status = status;

        if (status === 'delivered') {
          message.deliveredTo.push({
            userId,
            deliveredAt: Date.now(),
          });
        } else if (status === 'read') {
          message.readBy.push({
            userId,
            readAt: Date.now(),
          });
        }

        await message.save();

        // Notify sender
        io.to(`chat:${chatId}`).emit('message:status:update', {
          messageId,
          status,
          userId,
        });
      } catch (error) {
        logger.error('Update message status error:', error);
      }
    });

    /**
     * Typing indicator start
     */
    socket.on('typing:start', async (data) => {
      const { chatId } = data;
      await setTyping(chatId, userId, true);
      
      socket.to(`chat:${chatId}`).emit('typing:indicator', {
        chatId,
        userId,
        isTyping: true,
      });
    });

    /**
     * Typing indicator stop
     */
    socket.on('typing:stop', async (data) => {
      const { chatId } = data;
      await setTyping(chatId, userId, false);
      
      socket.to(`chat:${chatId}`).emit('typing:indicator', {
        chatId,
        userId,
        isTyping: false,
      });
    });

    /**
     * WebRTC signaling for calls
     */
    socket.on('call:offer', (data) => {
      const { receiverId, offer, callId } = data;
      const receiverSockets = userSockets.get(receiverId);
      
      if (receiverSockets) {
        receiverSockets.forEach(socketId => {
          io.to(socketId).emit('call:incoming', {
            callerId: userId,
            offer,
            callId,
          });
        });
      }
    });

    socket.on('call:answer', (data) => {
      const { callerId, answer, callId } = data;
      const callerSockets = userSockets.get(callerId);
      
      if (callerSockets) {
        callerSockets.forEach(socketId => {
          io.to(socketId).emit('call:answered', {
            receiverId: userId,
            answer,
            callId,
          });
        });
      }
    });

    socket.on('call:ice-candidate', (data) => {
      const { targetUserId, candidate, callId } = data;
      const targetSockets = userSockets.get(targetUserId);
      
      if (targetSockets) {
        targetSockets.forEach(socketId => {
          io.to(socketId).emit('call:ice-candidate', {
            candidate,
            callId,
          });
        });
      }
    });

    socket.on('call:end', (data) => {
      const { targetUserId, callId } = data;
      const targetSockets = userSockets.get(targetUserId);
      
      if (targetSockets) {
        targetSockets.forEach(socketId => {
          io.to(socketId).emit('call:ended', {
            callId,
          });
        });
      }
    });

    /**
     * Disconnect
     */
    socket.on('disconnect', () => {
      logger.info(`User disconnected: ${userId}`);

      // Remove socket from user's connections
      const sockets = userSockets.get(userId);
      if (sockets) {
        sockets.delete(socket.id);
        
        // If no more connections, update presence
        if (sockets.size === 0) {
          userSockets.delete(userId);
          setPresence(userId, 'offline');
          socket.broadcast.emit('presence:change', {
            userId,
            status: 'offline',
            lastSeen: Date.now(),
          });
        }
      }
    });
  });
};

/**
 * Get user's socket IDs
 */
const getUserSockets = (userId) => {
  return userSockets.get(userId) || new Set();
};

/**
 * Check if user is online
 */
const isUserOnline = (userId) => {
  return userSockets.has(userId);
};

module.exports = {
  initializeSocket,
  getUserSockets,
  isUserOnline,
};
