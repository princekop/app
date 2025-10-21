const path = require('path');
const fs = require('fs').promises;
const { generateImageThumbnail, compressImage } = require('../utils/mediaProcessor');
const logger = require('../config/logger');

/**
 * Upload media file
 */
const uploadMedia = async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: 'No file uploaded',
      });
    }

    const file = req.file;
    const mediaUrl = `/media/${path.basename(path.dirname(file.path))}/${file.filename}`;
    
    let thumbnailUrl = null;

    // Generate thumbnail for images
    if (file.mimetype.startsWith('image/')) {
      const thumbnailPath = path.join(
        process.env.MEDIA_STORAGE_PATH || './uploads',
        'thumbnails',
        `thumb_${file.filename}`
      );

      await generateImageThumbnail(file.path, thumbnailPath);
      thumbnailUrl = `/media/thumbnails/thumb_${file.filename}`;

      // Compress original image
      await compressImage(file.path);
    }

    res.json({
      success: true,
      message: 'File uploaded successfully',
      data: {
        mediaUrl,
        thumbnailUrl,
        type: file.mimetype,
        size: file.size,
        filename: file.filename,
      },
    });
  } catch (error) {
    logger.error('Upload media error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to upload file',
    });
  }
};

/**
 * Download/serve media file
 */
const getMedia = async (req, res) => {
  try {
    const { folder, filename } = req.params;
    const filePath = path.join(
      process.env.MEDIA_STORAGE_PATH || './uploads',
      folder,
      filename
    );

    // Check if file exists
    try {
      await fs.access(filePath);
    } catch {
      return res.status(404).json({
        success: false,
        message: 'File not found',
      });
    }

    res.sendFile(path.resolve(filePath));
  } catch (error) {
    logger.error('Get media error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to get file',
    });
  }
};

/**
 * Delete media file
 */
const deleteMedia = async (req, res) => {
  try {
    const { folder, filename } = req.params;
    const filePath = path.join(
      process.env.MEDIA_STORAGE_PATH || './uploads',
      folder,
      filename
    );

    // Delete file
    await fs.unlink(filePath);

    // Delete thumbnail if exists
    if (folder === 'images') {
      const thumbnailPath = path.join(
        process.env.MEDIA_STORAGE_PATH || './uploads',
        'thumbnails',
        `thumb_${filename}`
      );

      try {
        await fs.unlink(thumbnailPath);
      } catch {
        // Thumbnail might not exist
      }
    }

    res.json({
      success: true,
      message: 'File deleted successfully',
    });
  } catch (error) {
    logger.error('Delete media error:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to delete file',
    });
  }
};

module.exports = {
  uploadMedia,
  getMedia,
  deleteMedia,
};
