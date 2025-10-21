const sharp = require('sharp');
const path = require('path');
const fs = require('fs').promises;
const logger = require('../config/logger');

/**
 * Generate thumbnail for image
 */
const generateImageThumbnail = async (inputPath, outputPath, width = 200, height = 200) => {
  try {
    await sharp(inputPath)
      .resize(width, height, {
        fit: 'cover',
        position: 'center',
      })
      .jpeg({ quality: 80 })
      .toFile(outputPath);

    return outputPath;
  } catch (error) {
    logger.error('Error generating thumbnail:', error);
    return null;
  }
};

/**
 * Compress image
 */
const compressImage = async (inputPath, outputPath = null, quality = 80) => {
  try {
    const output = outputPath || inputPath;
    
    await sharp(inputPath)
      .jpeg({ quality, progressive: true })
      .toFile(output + '.tmp');

    await fs.rename(output + '.tmp', output);

    return output;
  } catch (error) {
    logger.error('Error compressing image:', error);
    return inputPath;
  }
};

/**
 * Get media metadata
 */
const getMediaMetadata = async (filePath) => {
  try {
    const metadata = await sharp(filePath).metadata();
    return {
      width: metadata.width,
      height: metadata.height,
      format: metadata.format,
      size: metadata.size,
    };
  } catch (error) {
    logger.error('Error getting metadata:', error);
    return null;
  }
};

/**
 * Delete file
 */
const deleteFile = async (filePath) => {
  try {
    await fs.unlink(filePath);
    return true;
  } catch (error) {
    logger.error('Error deleting file:', error);
    return false;
  }
};

module.exports = {
  generateImageThumbnail,
  compressImage,
  getMediaMetadata,
  deleteFile,
};
