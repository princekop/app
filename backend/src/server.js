require('dotenv').config();
const express = require('express');
const http = require('http');
const { Server } = require('socket.io');
const cors = require('cors');
const helmet = require('helmet');
const path = require('path');

const { connectDatabase } = require('./config/database');
const { connectRedis } = require('./config/redis');
const logger = require('./config/logger');
const { authenticateSocket } = require('./middleware/auth');
const { errorHandler, notFound } = require('./middleware/errorHandler');
const { initializeSocket } = require('./socket/socketHandler');

// Import routes
const authRoutes = require('./routes/authRoutes');
const userRoutes = require('./routes/userRoutes');
const chatRoutes = require('./routes/chatRoutes');
const groupRoutes = require('./routes/groupRoutes');
const mediaRoutes = require('./routes/mediaRoutes');
const statusRoutes = require('./routes/statusRoutes');
const callRoutes = require('./routes/callRoutes');
const contactsRoutes = require('./routes/contacts'); // 📇 Contact sync
const adminRoutes = require('./routes/admin'); // 🔧 Admin (testing only)

// Initialize Express app
const app = express();
const server = http.createServer(app);

// Initialize Socket.IO
const io = new Server(server, {
  cors: {
    origin: process.env.CORS_ORIGIN || '*',
    methods: ['GET', 'POST'],
    credentials: true,
  },
});

// Middleware
// Disable helmet for development to avoid CORS issues
if (process.env.NODE_ENV === 'production') {
  app.use(helmet());
}

// Very permissive CORS for development
app.use(cors({
  origin: '*', // Allow all origins
  credentials: false, // Don't require credentials for now
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS', 'PATCH'],
  allowedHeaders: '*',
  exposedHeaders: '*',
}));

// Handle preflight requests
app.options('*', cors());

app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Logging middleware
app.use((req, res, next) => {
  logger.info(`${req.method} ${req.url}`);
  next();
});

// Health check
app.get('/health', (req, res) => {
  res.json({
    success: true,
    message: 'Server is running',
    timestamp: new Date().toISOString(),
  });
});

// API routes
app.use('/api/auth', authRoutes);
app.use('/api/users', userRoutes);
app.use('/api/chats', chatRoutes);
app.use('/api/groups', groupRoutes);
app.use('/api/media', mediaRoutes);
app.use('/api/status', statusRoutes);
app.use('/api/calls', callRoutes);
app.use('/api/contacts', contactsRoutes); // 📇 Contact sync
app.use('/api/admin', adminRoutes); // 🔧 Admin (TESTING ONLY - REMOVE IN PRODUCTION!)

// Serve static files
app.use('/media', express.static(path.join(__dirname, '../uploads')));

// 404 handler
app.use(notFound);

// Error handler
app.use(errorHandler);

// Socket.IO authentication middleware
io.use(authenticateSocket);

// Initialize socket handlers
initializeSocket(io);

// Start server
const PORT = process.env.PORT || 3000;
const HOST = process.env.HOST || '0.0.0.0';

const startServer = async () => {
  try {
    // Connect to database
    await connectDatabase();

    // Connect to Redis
    await connectRedis();

    // Start server
    server.listen(PORT, HOST, () => {
      logger.info(`🚀 Server running on http://${HOST}:${PORT}`);
      logger.info(`📡 WebSocket server ready`);
      logger.info(`📁 Media storage: ${process.env.MEDIA_STORAGE_PATH || './uploads'}`);
      logger.info(`🔒 Environment: ${process.env.NODE_ENV || 'development'}`);
      
      console.log(`
╔════════════════════════════════════════════╗
║   🚀 Zingo Backend Server Started          ║
╠════════════════════════════════════════════╣
║   API:        http://${HOST}:${PORT}        ║
║   WebSocket:  ws://${HOST}:${PORT}          ║
║   Health:     http://${HOST}:${PORT}/health║
╚════════════════════════════════════════════╝
      `);
    });
  } catch (error) {
    logger.error('Failed to start server:', error);
    process.exit(1);
  }
};

// Handle graceful shutdown
process.on('SIGTERM', () => {
  logger.info('SIGTERM signal received: closing server');
  server.close(() => {
    logger.info('Server closed');
    process.exit(0);
  });
});

process.on('SIGINT', () => {
  logger.info('SIGINT signal received: closing server');
  server.close(() => {
    logger.info('Server closed');
    process.exit(0);
  });
});

// Handle unhandled rejections
process.on('unhandledRejection', (err) => {
  logger.error('Unhandled rejection:', err);
  process.exit(1);
});

startServer();

module.exports = { app, server, io };
