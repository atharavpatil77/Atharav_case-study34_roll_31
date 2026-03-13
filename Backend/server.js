// ─────────────────────────────────────────────────────────────────────────────
// server.js — Express application bootstrap.
// ─────────────────────────────────────────────────────────────────────────────

'use strict';

require('dotenv').config();

const express    = require('express');
const cors       = require('cors');
const helmet     = require('helmet');
const morgan     = require('morgan');
const rateLimit  = require('express-rate-limit');

const config         = require('./config/config');
const weatherRoutes  = require('./routes/weatherRoutes');
const { errorHandler, notFoundHandler } = require('./middleware/errorHandler');

const app = express();

// ─────────────────────────────────────────────────────────────────────────────
// Security headers
// ─────────────────────────────────────────────────────────────────────────────

app.use(helmet());

// ─────────────────────────────────────────────────────────────────────────────
// CORS — allows the Flutter app (and any other client) to call this API.
// Restrict CORS_ORIGIN in .env for production.
// ─────────────────────────────────────────────────────────────────────────────

app.use(cors({
  origin: config.corsOrigin,
  methods: ['GET'],
  allowedHeaders: ['Content-Type', 'Authorization'],
}));

// ─────────────────────────────────────────────────────────────────────────────
// Request logging (skip in test environments)
// ─────────────────────────────────────────────────────────────────────────────

if (config.nodeEnv !== 'test') {
  app.use(morgan(config.isDev ? 'dev' : 'combined'));
}

// ─────────────────────────────────────────────────────────────────────────────
// Body parsing
// ─────────────────────────────────────────────────────────────────────────────

app.use(express.json());
app.use(express.urlencoded({ extended: false }));

// ─────────────────────────────────────────────────────────────────────────────
// Global rate limiting — protects both the server and the OWM API quota.
// ─────────────────────────────────────────────────────────────────────────────

const limiter = rateLimit({
  windowMs: config.rateLimit.windowMs,
  max:      config.rateLimit.max,
  standardHeaders: true,
  legacyHeaders:   false,
  message: {
    success: false,
    code:    'TOO_MANY_REQUESTS',
    message: 'Too many requests. Please wait and try again.',
  },
});

app.use('/api', limiter);

// ─────────────────────────────────────────────────────────────────────────────
// Health check — useful for load-balancers / uptime monitors
// ─────────────────────────────────────────────────────────────────────────────

app.get('/health', (req, res) => {
  res.json({
    success: true,
    status:  'ok',
    service: 'weather-forecast-backend',
    timestamp: new Date().toISOString(),
  });
});

// ─────────────────────────────────────────────────────────────────────────────
// API routes
// ─────────────────────────────────────────────────────────────────────────────

app.use('/api', weatherRoutes);

// ─────────────────────────────────────────────────────────────────────────────
// 404 + global error handler (must be last)
// ─────────────────────────────────────────────────────────────────────────────

app.use(notFoundHandler);
app.use(errorHandler);

// ─────────────────────────────────────────────────────────────────────────────
// Start server
// ─────────────────────────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────────────────────────
// Start server — auto-increments port on EADDRINUSE so it never hard-crashes
// ─────────────────────────────────────────────────────────────────────────────

function startServer(port) {
  const server = app.listen(port, () => {
    console.log('\x1b[32m');
    console.log('  ╔══════════════════════════════════════════╗');
    console.log(`  ║  Weather Forecast API  •  Port ${port}      ║`);
    console.log(`  ║  Mode: ${config.nodeEnv.padEnd(34)}║`);
    console.log('  ║                                          ║');
    console.log('  ║  Endpoints:                              ║');
    console.log('  ║  GET /api/weather?city=London            ║');
    console.log('  ║  GET /api/forecast?city=London           ║');
    console.log('  ║  GET /api/weather/full?city=London       ║');
    console.log('  ║  GET /health                             ║');
    console.log('  ╚══════════════════════════════════════════╝');
    console.log('\x1b[0m');
  });

  server.on('error', (err) => {
    if (err.code === 'EADDRINUSE') {
      console.warn(`\x1b[33m[SERVER] Port ${port} is busy — trying ${port + 1}...\x1b[0m`);
      server.close();
      startServer(port + 1);
    } else {
      console.error('\x1b[31m[SERVER] Fatal error:\x1b[0m', err.message);
      process.exit(1);
    }
  });

  // Graceful shutdown
  process.on('SIGTERM', () => {
    console.log('SIGTERM received — shutting down gracefully…');
    server.close(() => process.exit(0));
  });

  process.on('SIGINT', () => {
    console.log('\nSIGINT received — shutting down gracefully…');
    server.close(() => process.exit(0));
  });

  return server;
}

startServer(config.port);

module.exports = app; // exported for testing
