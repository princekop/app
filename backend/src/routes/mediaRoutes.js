const express = require('express');
const router = express.Router();
const mediaController = require('../controllers/mediaController');
const { authenticate } = require('../middleware/auth');
const upload = require('../middleware/upload');

router.post('/upload', authenticate, upload.single('file'), mediaController.uploadMedia);
router.get('/:folder/:filename', mediaController.getMedia);
router.delete('/:folder/:filename', authenticate, mediaController.deleteMedia);

module.exports = router;
