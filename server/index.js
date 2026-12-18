require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const scanRoutes = require('./routes/scan');

const app = express();
const PORT = process.env.PORT || 3000;

// Security Middlewares
app.use(helmet());
app.use(cors());
app.use(express.json());

// Rate Limiting (max 60 requests per minute per IP)
const apiLimiter = rateLimit({
  windowMs: 60 * 1000,
  max: 60,
  message: {
    success: false,
    error: 'Too many requests from this IP address. Please try again later.',
  },
});

app.use('/api/v1', apiLimiter);

// Routes
app.use('/api/v1', scanRoutes);

app.get('/health', (req, res) => {
  res.json({ status: 'ok', service: 'URLGuard Security Backend', timestamp: new Date().toISOString() });
});

app.listen(PORT, () => {
  console.log(`[URLGuard Server] Security API running on port ${PORT}`);
});
