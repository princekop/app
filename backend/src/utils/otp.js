const OTP = require('../models/OTP');
const logger = require('../config/logger');

// 📱 Twilio SMS Service
let twilioClient;
try {
  if (process.env.TWILIO_ACCOUNT_SID && 
      process.env.TWILIO_AUTH_TOKEN &&
      process.env.TWILIO_ACCOUNT_SID.startsWith('AC')) {
    const twilio = require('twilio');
    twilioClient = twilio(
      process.env.TWILIO_ACCOUNT_SID,
      process.env.TWILIO_AUTH_TOKEN
    );
    logger.info('✅ Twilio SMS service initialized');
  } else {
    logger.warn('⚠️  Twilio credentials not configured - OTP will be logged to console');
  }
} catch (error) {
  logger.warn('⚠️  Twilio initialization failed - OTP will be logged to console');
}

/**
 * Generate random 6-digit OTP
 */
const generateOTP = () => {
  return Math.floor(100000 + Math.random() * 900000).toString();
};

/**
 * Create and store OTP
 */
const createOTP = async (identifier, type = 'register') => {
  try {
    const code = generateOTP();
    const expiryMinutes = parseInt(process.env.OTP_EXPIRY_MINUTES) || 5;
    
    const otp = await OTP.create({
      identifier,
      code,
      type,
      expiresAt: new Date(Date.now() + expiryMinutes * 60 * 1000),
    });

    // 📱 Send SMS via Twilio (if configured)
    if (twilioClient && identifier.startsWith('+')) {
      try {
        await twilioClient.messages.create({
          body: `Your Zingo verification code is: ${code}\n\nThis code will expire in ${expiryMinutes} minutes.`,
          from: process.env.TWILIO_PHONE_NUMBER,
          to: identifier
        });
        logger.info(`✅ SMS sent to ${identifier}`);
        console.log(`\n📱 SMS sent to ${identifier}\n`);
      } catch (smsError) {
        logger.error(`❌ SMS failed for ${identifier}:`, smsError.message);
        console.log(`\n⚠️  SMS failed, but OTP created: ${code}\n`);
      }
    } else {
      // Development mode or email - just log it
      logger.info(`📝 OTP for ${identifier}: ${code}`);
      console.log(`\n🔐 OTP CODE: ${code}\n`);
    }

    return otp;
  } catch (error) {
    logger.error('Error creating OTP:', error);
    throw error;
  }
};

/**
 * Verify OTP
 */
const verifyOTP = async (identifier, code) => {
  try {
    const otp = await OTP.findOne({
      identifier,
      code,
      isUsed: false,
      expiresAt: { $gt: new Date() },
    });

    if (!otp) {
      return { valid: false, message: 'Invalid or expired OTP' };
    }

    // Check attempts
    if (otp.attempts >= 3) {
      return { valid: false, message: 'Too many attempts. Request a new OTP.' };
    }

    // Mark as used
    otp.isUsed = true;
    await otp.save();

    return { valid: true, message: 'OTP verified successfully' };
  } catch (error) {
    logger.error('Error verifying OTP:', error);
    return { valid: false, message: 'Verification failed' };
  }
};

/**
 * Increment failed attempts
 */
const incrementAttempts = async (identifier, code) => {
  try {
    await OTP.updateOne(
      { identifier, code },
      { $inc: { attempts: 1 } }
    );
  } catch (error) {
    logger.error('Error incrementing attempts:', error);
  }
};

module.exports = {
  generateOTP,
  createOTP,
  verifyOTP,
  incrementAttempts,
};
