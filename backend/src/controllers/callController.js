const Call = require('../models/Call');
const logger = require('../config/logger');

/**
 * Get TURN/STUN server configuration
 */
const getIceServers = () => {
  return [
    {
      urls: [process.env.STUN_SERVER_URL || 'stun:stun.l.google.com:19302'],
    },
    {
      urls: [process.env.TURN_SERVER_URL || 'turn:turn.localserver.test:3478'],
      username: process.env.TURN_USERNAME || 'zingouser',
      credential: process.env.TURN_PASSWORD || 'zingopass',
    },
  ];
};

/**
 * Initiate call
 */
const initiateCall = async (req, res) => {
  try {
    const { receiverId, type } = req.body;

    const call = await Call.create({
      callerId: req.userId,
      receiverId,
      type,
      status: 'initiated',
      iceServers: getIceServers(),
    });

    const populatedCall = await Call.findById(call._id)
      .populate('callerId', 'name avatar')
      .populate('receiverId', 'name avatar');

    res.status(201).json({
      success: true,
      message: 'Call initiated',
      data: { call: populatedCall },
    });
  } catch (error) {
    logger.error('Initiate call error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to initiate call',
    });
  }
};

/**
 * Answer call
 */
const answerCall = async (req, res) => {
  try {
    const { id } = req.params;

    const call = await Call.findOne({
      _id: id,
      receiverId: req.userId,
    });

    if (!call) {
      return res.status(404).json({
        success: false,
        message: 'Call not found',
      });
    }

    call.status = 'answered';
    call.startedAt = Date.now();
    await call.save();

    const populatedCall = await Call.findById(call._id)
      .populate('callerId', 'name avatar')
      .populate('receiverId', 'name avatar');

    res.json({
      success: true,
      message: 'Call answered',
      data: { call: populatedCall },
    });
  } catch (error) {
    logger.error('Answer call error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to answer call',
    });
  }
};

/**
 * Decline call
 */
const declineCall = async (req, res) => {
  try {
    const { id } = req.params;

    const call = await Call.findOne({
      _id: id,
      receiverId: req.userId,
    });

    if (!call) {
      return res.status(404).json({
        success: false,
        message: 'Call not found',
      });
    }

    call.status = 'declined';
    call.endedAt = Date.now();
    await call.save();

    res.json({
      success: true,
      message: 'Call declined',
    });
  } catch (error) {
    logger.error('Decline call error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to decline call',
    });
  }
};

/**
 * End call
 */
const endCall = async (req, res) => {
  try {
    const { id } = req.params;

    const call = await Call.findOne({
      _id: id,
      $or: [
        { callerId: req.userId },
        { receiverId: req.userId },
      ],
    });

    if (!call) {
      return res.status(404).json({
        success: false,
        message: 'Call not found',
      });
    }

    call.status = 'ended';
    call.endedAt = Date.now();
    
    if (call.startedAt) {
      call.duration = Math.floor((call.endedAt - call.startedAt) / 1000);
    }

    await call.save();

    res.json({
      success: true,
      message: 'Call ended',
      data: { 
        duration: call.duration,
      },
    });
  } catch (error) {
    logger.error('End call error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to end call',
    });
  }
};

/**
 * Get call history
 */
const getCallHistory = async (req, res) => {
  try {
    const calls = await Call.find({
      $or: [
        { callerId: req.userId },
        { receiverId: req.userId },
      ],
    })
      .populate('callerId', 'name avatar')
      .populate('receiverId', 'name avatar')
      .sort({ createdAt: -1 })
      .limit(50);

    res.json({
      success: true,
      data: { calls },
    });
  } catch (error) {
    logger.error('Get call history error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to get call history',
    });
  }
};

module.exports = {
  getIceServers,
  initiateCall,
  answerCall,
  declineCall,
  endCall,
  getCallHistory,
};
