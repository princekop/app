const express = require('express');
const router = express.Router();
const userController = require('../controllers/userController');
const { authenticate } = require('../middleware/auth');
const { validate, schemas } = require('../middleware/validator');

router.use(authenticate);

router.get('/search', userController.searchUsers);
router.get('/contacts', userController.getContacts);
router.post('/contacts', userController.addContact);
router.get('/:id', userController.getUserById);
router.put('/profile', validate(schemas.updateProfile), userController.updateProfile);
router.put('/status', userController.updateStatus);
router.put('/keys', userController.updateKeys);
router.get('/:userId/keys', userController.getUserKeys);

module.exports = router;
