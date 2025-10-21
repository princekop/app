const express = require('express');
const router = express.Router();
const statusController = require('../controllers/statusController');
const { authenticate } = require('../middleware/auth');
const { validate, schemas } = require('../middleware/validator');

router.use(authenticate);

router.post('/', validate(schemas.postStatus), statusController.postStatus);
router.get('/', statusController.getStatuses);
router.post('/:id/view', statusController.viewStatus);
router.get('/:id/viewers', statusController.getStatusViewers);
router.delete('/:id', statusController.deleteStatus);

module.exports = router;
