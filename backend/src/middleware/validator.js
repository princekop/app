const Joi = require('joi');

/**
 * Validate request body against schema
 */
const validate = (schema) => {
  return (req, res, next) => {
    const { error } = schema.validate(req.body, { abortEarly: false });

    if (error) {
      const errors = error.details.map(detail => detail.message);
      return res.status(400).json({
        success: false,
        message: 'Validation error',
        errors,
      });
    }

    next();
  };
};

// Validation schemas
const schemas = {
  register: Joi.object({
    phone: Joi.string().pattern(/^\+?[1-9]\d{1,14}$/).optional(),
    email: Joi.string().email().optional(),
    name: Joi.string().min(2).max(50).required(),
    password: Joi.string().min(6).required(),
  }).or('phone', 'email'),

  login: Joi.object({
    identifier: Joi.string().required(), // phone or email
    password: Joi.string().required(),
  }),

  verifyOTP: Joi.object({
    identifier: Joi.string().required(),
    code: Joi.string().length(6).required(),
  }),

  sendMessage: Joi.object({
    chatId: Joi.string().optional(),
    receiverId: Joi.string().optional(),
    type: Joi.string().valid('text', 'image', 'video', 'audio', 'document', 'location', 'contact').default('text'),
    content: Joi.string().optional(),
    mediaUrl: Joi.string().optional(),
    replyTo: Joi.string().optional(),
  }).or('chatId', 'receiverId'),

  createGroup: Joi.object({
    name: Joi.string().min(1).max(50).required(),
    description: Joi.string().max(200).optional(),
    participants: Joi.array().items(Joi.string()).min(2).required(),
  }),

  updateProfile: Joi.object({
    name: Joi.string().min(2).max(50).optional(),
    about: Joi.string().max(139).optional(),
    avatar: Joi.string().optional(),
  }),

  postStatus: Joi.object({
    type: Joi.string().valid('text', 'image', 'video').required(),
    content: Joi.string().optional(),
    mediaUrl: Joi.string().optional(),
    backgroundColor: Joi.string().optional(),
  }),
};

module.exports = { validate, schemas };
