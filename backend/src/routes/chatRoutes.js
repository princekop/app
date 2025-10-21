const express = require('express');
const router = express.Router();
const chatController = require('../controllers/chatController');
const { authenticate } = require('../middleware/auth');
const { validate, schemas } = require('../middleware/validator');

router.use(authenticate);

router.get('/', chatController.getChats);
router.post('/create', chatController.getOrCreateChat);
router.get('/:id/messages', chatController.getMessages);
router.post('/send', validate(schemas.sendMessage), chatController.sendMessage);
router.put('/messages/:messageId/status', chatController.updateMessageStatus);
router.delete('/messages/:messageId', chatController.deleteMessage);
router.delete('/:id', chatController.deleteChat);

module.exports = router;
