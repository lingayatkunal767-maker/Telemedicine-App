const express = require('express');
const { PrismaClient } = require('@prisma/client');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const rateLimit = require('express-rate-limit');
require('dotenv').config();

const app = express();
const prisma = new PrismaClient({
  log: process.env.NODE_ENV === 'development' ? ['error', 'warn'] : ['error'],
  datasources: {
    db: {
      url: process.env.DATABASE_URL,
    },
  },
});

// ═══════════════════════════════════════════════════════════════════════════
// MIDDLEWARE
// ═══════════════════════════════════════════════════════════════════════════

// Security middleware
app.use(helmet());

// CORS configuration - Allow multiple origins for development
const allowedOrigins = [
  'http://localhost:3000',
  'http://localhost:49837',
  'http://192.168.0.101:5000',
  'http://192.168.0.101:3000',
  'http://127.0.0.1:3000',
];

app.use(cors({
  origin: function (origin, callback) {
    // Allow requests with no origin (like mobile apps or curl requests)
    if (!origin) return callback(null, true);
    
    // In development, allow all localhost and local network origins
    if (process.env.NODE_ENV === 'development') {
      if (origin.startsWith('http://localhost:') || 
          origin.startsWith('http://127.0.0.1:') ||
          origin.startsWith('http://192.168.')) {
        return callback(null, true);
      }
    }
    
    // Check if origin is in allowed list
    if (allowedOrigins.indexOf(origin) !== -1) {
      callback(null, true);
    } else {
      callback(new Error('Not allowed by CORS'));
    }
  },
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));

// Body parser with increased limits and timeout
app.use(express.json({ limit: '50mb' }));
app.use(express.urlencoded({ extended: true, limit: '50mb' }));

// Request timeout middleware - give requests 4 minutes to complete
app.use((req, res, next) => {
  req.setTimeout(240000); // 4 minutes
  res.setTimeout(240000); // 4 minutes
  next();
});

// Logging
if (process.env.NODE_ENV === 'development') {
  app.use(morgan('dev'));
}

// Rate limiting - more lenient for development
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 1000, // increased from 100 to 1000 requests per windowMs
  message: 'Too many requests from this IP, please try again later.',
  standardHeaders: true,
  legacyHeaders: false,
});
app.use('/api/', limiter);

// ═══════════════════════════════════════════════════════════════════════════
// DATABASE CONNECTION TEST
// ═══════════════════════════════════════════════════════════════════════════

async function testDatabaseConnection() {
  try {
    await prisma.$connect();
    console.log('✓ PostgreSQL Connected via Prisma');
  } catch (error) {
    console.error('⚠️  PostgreSQL Connection Warning:', error.message);
    console.error('⚠️  Server will continue running. Some features may be unavailable.');
    console.error('💡 Tip: Check if your Aiven database is active or needs to be resumed.');
  }
}

testDatabaseConnection();

// ═══════════════════════════════════════════════════════════════════════════
// ROUTES
// ═══════════════════════════════════════════════════════════════════════════

// Health check
app.get('/health', (req, res) => {
  res.json({
    success: true,
    message: 'Upchar Sathi API is running',
    timestamp: new Date().toISOString(),
    environment: process.env.NODE_ENV
  });
});

// API routes
app.use('/api/auth', require('./routes/auth.routes'));
app.use('/api/users', require('./routes/user.routes'));
app.use('/api/doctors', require('./routes/doctor.routes'));
app.use('/api/appointments', require('./routes/appointment.routes'));
app.use('/api/medicines', require('./routes/medicine.routes'));
app.use('/api/records', require('./routes/record.routes'));
app.use('/api/zego', require('./routes/zego.routes'));
app.use('/api/meetings', require('./routes/meeting.routes'));
app.use('/api/pharmacies', require('./routes/pharmacy.routes'));

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'Route not found'
  });
});

// Global error handler
app.use((err, req, res, next) => {
  console.error('Error:', err.stack);
  res.status(err.statusCode || 500).json({
    success: false,
    message: err.message || 'Internal Server Error',
    ...(process.env.NODE_ENV === 'development' && { stack: err.stack })
  });
});

// ═══════════════════════════════════════════════════════════════════════════
// START SERVER
// ═══════════════════════════════════════════════════════════════════════════

const PORT = process.env.PORT || 5000;
const HOST = '0.0.0.0'; // Listen on all network interfaces

const server = app.listen(PORT, HOST, () => {
  // Get all network interfaces
  const os = require('os');
  const networkInterfaces = os.networkInterfaces();
  const addresses = [];
  
  // Extract IPv4 addresses
  for (const interfaceName in networkInterfaces) {
    const interfaces = networkInterfaces[interfaceName];
    for (const iface of interfaces) {
      // Skip internal and non-IPv4 addresses
      if (iface.family === 'IPv4' && !iface.internal) {
        addresses.push(iface.address);
      }
    }
  }

  console.log(`
╔════════════════════════════════════════════════════════════════╗
║                                                                ║
║        🏥  UPCHAR SATHI API SERVER RUNNING                    ║
║                                                                ║
║        Environment: ${process.env.NODE_ENV || 'development'}                              ║
║        Port: ${PORT}                                             ║
║        Binding: ${HOST} (all interfaces)                         ║
║        Time: ${new Date().toLocaleString()}                    ║
║                                                                ║
║        📡 Server accessible at:                                ║
║           • Local:    http://localhost:${PORT}                    ║
${addresses.map(addr => `║           • Network:  http://${addr}:${PORT}                    ║`).join('\n')}
║                                                                ║
║        💡 Flutter App will auto-detect network address         ║
║                                                                ║
╚════════════════════════════════════════════════════════════════╝
  `);
});

// ═══════════════════════════════════════════════════════════════════════════
// SERVER TIMEOUT CONFIGURATION
// ═══════════════════════════════════════════════════════════════════════════

// Set server timeout to 5 minutes (300000ms) to prevent 408 errors
server.timeout = 300000; // 5 minutes
server.keepAliveTimeout = 65000; // 65 seconds
server.headersTimeout = 66000; // 66 seconds (slightly more than keepAliveTimeout)

// Handle unhandled promise rejections
process.on('unhandledRejection', (err) => {
  console.error(`Unhandled Rejection: ${err.message}`);
  process.exit(1);
});

// Graceful shutdown
process.on('SIGTERM', async () => {
  console.log('SIGTERM received. Closing Prisma connection...');
  await prisma.$disconnect();
  process.exit(0);
});

// Export prisma for use in controllers
module.exports = { prisma };
