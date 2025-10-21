const express = require('express');
const router = express.Router();
const groupController = require('../controllers/groupController');
const { authenticate } = require('../middleware/auth');
const { validate, schemas } = require('../middleware/validator');

router.use(authenticate);

router.post('/', validate(schemas.createGroup), groupController.createGroup);
router.get('/', groupController.getGroups);
router.get('/:id', groupController.getGroup);
router.put('/:id', groupController.updateGroup);
router.post('/:id/members', groupController.addMembers);
router.delete('/:id/members/:userId', groupController.removeMember);
router.post('/:id/leave', groupController.leaveGroup);
router.post('/:id/make-admin/:userId', groupController.makeAdmin);

module.exports = router;
