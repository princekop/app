const redis = require('redis');
const logger = require('./logger');

let redisClient = null;

/**
 * Initialize Redis connection
 */
const connectRedis = async () => {
  try {
    redisClient = redis.createClient({
      host: process.env.REDIS_HOST || 'localhost',
      port: process.env.REDIS_PORT || 6379,
      password: process.env.REDIS_PASSWORD || undefined,
    });

    redisClient.on('error', (err) => {
      logger.error('Redis error:', err);
    });

    redisClient.on('connect', () => {
      logger.info('Redis connected');
    });

    await redisClient.connect();

    return redisClient;
  } catch (error) {
    logger.error('Redis connection failed:', error);
    // Continue without Redis (optional cache)
    return null;
  }
};

/**
 * Get Redis client instance
 */
const getRedisClient = () => {
  return redisClient;
};

/**
 * Set presence (online status)
 */
const setPresence = async (userId, status) => {
  if (!redisClient) return;
  try {
    await redisClient.hSet('user:presence', userId, JSON.stringify({
      status,
      lastSeen: Date.now()
    }));
    
    if (status === 'online') {
      await redisClient.expire(`user:presence:${userId}`, 300); // 5 minutes TTL
    }
  } catch (error) {
    logger.error('Error setting presence:', error);
  }
};

/**
 * Get user presence
 */
const getPresence = async (userId) => {
  if (!redisClient) return null;
  try {
    const data = await redisClient.hGet('user:presence', userId);
    return data ? JSON.parse(data) : null;
  } catch (error) {
    logger.error('Error getting presence:', error);
    return null;
  }
};

/**
 * Set typing indicator
 */
const setTyping = async (chatId, userId, isTyping) => {
  if (!redisClient) return;
  try {
    const key = `typing:${chatId}`;
    if (isTyping) {
      await redisClient.sAdd(key, userId);
      await redisClient.expire(key, 10); // 10 seconds TTL
    } else {
      await redisClient.sRem(key, userId);
    }
  } catch (error) {
    logger.error('Error setting typing:', error);
  }
};

/**
 * Get typing users
 */
const getTypingUsers = async (chatId) => {
  if (!redisClient) return [];
  try {
    return await redisClient.sMembers(`typing:${chatId}`);
  } catch (error) {
    logger.error('Error getting typing users:', error);
    return [];
  }
};

/**
 * Cache data with expiry
 */
const cacheSet = async (key, value, expirySeconds = 3600) => {
  if (!redisClient) return;
  try {
    await redisClient.setEx(key, expirySeconds, JSON.stringify(value));
  } catch (error) {
    logger.error('Error caching data:', error);
  }
};

/**
 * Get cached data
 */
const cacheGet = async (key) => {
  if (!redisClient) return null;
  try {
    const data = await redisClient.get(key);
    return data ? JSON.parse(data) : null;
  } catch (error) {
    logger.error('Error getting cached data:', error);
    return null;
  }
};

/**
 * Delete cached data
 */
const cacheDel = async (key) => {
  if (!redisClient) return;
  try {
    await redisClient.del(key);
  } catch (error) {
    logger.error('Error deleting cached data:', error);
  }
};

module.exports = {
  connectRedis,
  getRedisClient,
  setPresence,
  getPresence,
  setTyping,
  getTypingUsers,
  cacheSet,
  cacheGet,
  cacheDel
};
