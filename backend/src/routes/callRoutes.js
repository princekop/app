const express = require('express');
const router = express.Router();
const callController = require('../controllers/callController');
const { authenticate } = require('../middleware/auth');

router.use(authenticate);

router.post('/initiate', callController.initiateCall);
router.post('/:id/answer', callController.answerCall);
router.post('/:id/decline', callController.declineCall);
router.post('/:id/end', callController.endCall);
router.get('/history', callController.getCallHistory);

module.exports = router;
