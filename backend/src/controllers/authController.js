const User = require('../models/User');
const { generateAccessToken, generateRefreshToken, verifyToken } = require('../utils/jwt');
const { createOTP, verifyOTP } = require('../utils/otp');
const logger = require('../config/logger');

/**
 * Register new user
 */
const register = async (req, res) => {
  try {
    const { phone, email, name, password } = req.body;
    const identifier = phone || email;

    // Check if user exists
    const existingUser = await User.findOne({
      $or: [
        { phone: phone || null },
        { email: email || null },
      ],
    });

    if (existingUser) {
      return res.status(400).json({
        success: false,
        message: 'User already exists',
      });
    }

    // Create user
    const user = await User.create({
      phone,
      email,
      name,
      password,
      isVerified: false,
    });

    // Send OTP
    await createOTP(identifier, 'register');

    res.status(201).json({
      success: true,
      message: 'User registered. Please verify OTP.',
      data: {
        userId: user._id,
        identifier,
      },
    });
  } catch (error) {
    logger.error('Registration error:', error);
    res.status(500).json({
      success: false,
      message: 'Registration failed',
    });
  }
};

/**
 * Login user
 */
const login = async (req, res) => {
  try {
    const { identifier, password } = req.body;

    // Find user by phone or email
    const user = await User.findOne({
      $or: [
        { phone: identifier },
        { email: identifier },
      ],
    });

    if (!user) {
      return res.status(401).json({
        success: false,
        message: 'Invalid credentials',
      });
    }

    // Check password
    const isMatch = await user.comparePassword(password);
    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: 'Invalid credentials',
      });
    }

    // Generate tokens
    const accessToken = generateAccessToken(user._id);
    const refreshToken = generateRefreshToken(user._id);

    // Update last seen
    user.lastSeen = Date.now();
    user.isOnline = true;
    await user.save();

    res.json({
      success: true,
      message: 'Login successful',
      data: {
        user,
        accessToken,
        refreshToken,
      },
    });
  } catch (error) {
    logger.error('Login error:', error);
    res.status(500).json({
      success: false,
      message: 'Login failed',
    });
  }
};

/**
 * Verify OTP
 */
const verifyOTPCode = async (req, res) => {
  try {
    const { identifier, code } = req.body;

    const result = await verifyOTP(identifier, code);

    if (!result.valid) {
      return res.status(400).json({
        success: false,
        message: result.message,
      });
    }

    // Mark user as verified
    const user = await User.findOne({
      $or: [
        { phone: identifier },
        { email: identifier },
      ],
    });

    if (user) {
      user.isVerified = true;
      await user.save();

      // Generate tokens
      const accessToken = generateAccessToken(user._id);
      const refreshToken = generateRefreshToken(user._id);

      return res.json({
        success: true,
        message: 'OTP verified successfully',
        data: {
          user,
          accessToken,
          refreshToken,
        },
      });
    }

    res.json({
      success: true,
      message: result.message,
    });
  } catch (error) {
    logger.error('OTP verification error:', error);
    res.status(500).json({
      success: false,
      message: 'Verification failed',
    });
  }
};

/**
 * Resend OTP
 */
const resendOTP = async (req, res) => {
  try {
    const { identifier } = req.body;

    await createOTP(identifier, 'login');

    res.json({
      success: true,
      message: 'OTP sent successfully',
    });
  } catch (error) {
    logger.error('Resend OTP error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to send OTP',
    });
  }
};

/**
 * Refresh token
 */
const refreshToken = async (req, res) => {
  try {
    const { refreshToken } = req.body;

    if (!refreshToken) {
      return res.status(401).json({
        success: false,
        message: 'Refresh token required',
      });
    }

    const decoded = verifyToken(refreshToken, process.env.REFRESH_TOKEN_SECRET || process.env.JWT_SECRET);

    if (!decoded) {
      return res.status(401).json({
        success: false,
        message: 'Invalid refresh token',
      });
    }

    const user = await User.findById(decoded.userId);

    if (!user) {
      return res.status(401).json({
        success: false,
        message: 'User not found',
      });
    }

    const newAccessToken = generateAccessToken(user._id);
    const newRefreshToken = generateRefreshToken(user._id);

    res.json({
      success: true,
      data: {
        accessToken: newAccessToken,
        refreshToken: newRefreshToken,
      },
    });
  } catch (error) {
    logger.error('Refresh token error:', error);
    res.status(500).json({
      success: false,
      message: 'Token refresh failed',
    });
  }
};

/**
 * Get current user
 */
const getMe = async (req, res) => {
  try {
    res.json({
      success: true,
      data: {
        user: req.user,
      },
    });
  } catch (error) {
    logger.error('Get me error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to get user',
    });
  }
};

/**
 * Logout
 */
const logout = async (req, res) => {
  try {
    const user = await User.findById(req.userId);
    if (user) {
      user.isOnline = false;
      user.lastSeen = Date.now();
      await user.save();
    }

    res.json({
      success: true,
      message: 'Logged out successfully',
    });
  } catch (error) {
    logger.error('Logout error:', error);
    res.status(500).json({
      success: false,
      message: 'Logout failed',
    });
  }
};

module.exports = {
  register,
  login,
  verifyOTPCode,
  resendOTP,
  refreshToken,
  getMe,
  logout,
};
