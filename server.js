require('dotenv').config();
const express = require('express');
const session = require('express-session');
const cors = require('cors');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors({
    origin: true,
    credentials: true
}));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Session configuration
app.use(session({
    secret: process.env.SESSION_SECRET || 'iti-exam-secret',
    resave: false,
    saveUninitialized: false,
    cookie: {
        secure: false, // Set to true in production with HTTPS
        httpOnly: true,
        maxAge: 24 * 60 * 60 * 1000 // 24 hours
    }
}));

// Serve static files
app.use(express.static(path.join(__dirname, 'public')));

// Import routes
const authRoutes = require('./routes/auth');
const adminRoutes = require('./routes/admin');
const instructorRoutes = require('./routes/instructor');
const studentRoutes = require('./routes/student');

// API routes
app.use('/api/auth', authRoutes);
app.use('/api/admin', adminRoutes);
app.use('/api/instructor', instructorRoutes);
app.use('/api/student', studentRoutes);

// Redirect root to login
app.get('/', (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

// Handle dashboard redirects
app.get('/admin', (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'admin', 'dashboard.html'));
});

app.get('/instructor', (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'instructor', 'dashboard.html'));
});

app.get('/student', (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'student', 'dashboard.html'));
});

// Error handling middleware
app.use((err, req, res, next) => {
    console.error('Server error:', err);
    res.status(500).json({ error: 'Internal server error' });
});

// Start server
app.listen(PORT, async () => {
    console.log(`
╔════════════════════════════════════════════════════╗
║     ITI Examination System - Server Started        ║
╠════════════════════════════════════════════════════╣
║  🚀 Server running at: http://localhost:${PORT}        ║
║  📚 API Endpoints:                                 ║
║     - POST /api/auth/login                         ║
║     - GET  /api/admin/*    (Admin routes)          ║
║     - GET  /api/instructor/* (Instructor routes)   ║
║     - GET  /api/student/*  (Student routes)        ║
╚════════════════════════════════════════════════════╝
    `);
    
    // Test database connection
    try {
        const { getPool } = require('./db/connection');
        await getPool();
        console.log('✅ Database connection established successfully!');
    } catch (error) {
        console.error('❌ Database connection failed:', error.message);
    }
});
