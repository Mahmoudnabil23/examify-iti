const express = require('express');
const router = express.Router();
const { executeSP, executeQuery, sql } = require('../db/spHelper');

// POST /api/auth/login
router.post('/login', async (req, res) => {
    try {
        const { email, password } = req.body;

        if (!email || !password) {
            return res.status(400).json({ error: 'Email and password are required' });
        }

        // Query to find user by email and password
        const result = await executeQuery(`
            SELECT p.ID, p.Name, p.Email, p.Type, p.Password
            FROM Persons p
            WHERE p.Email = '${email.replace(/'/g, "''")}'
        `);

        if (result.recordset.length === 0) {
            return res.status(401).json({ error: 'Invalid email or password' });
        }

        const user = result.recordset[0];

        // Simple password check (in production, use bcrypt)
        // For now, we're matching against the hashed_password_X format from seed data
        if (user.Password !== password) {
            return res.status(401).json({ error: 'Invalid email or password' });
        }

        // Get additional info based on role
        let additionalInfo = {};
        if (user.Type === 'Student') {
            const studentResult = await executeQuery(`
                SELECT Intake FROM Students WHERE ID = ${user.ID}
            `);
            if (studentResult.recordset.length > 0) {
                additionalInfo.Intake = studentResult.recordset[0].Intake;
            }
        } else if (user.Type === 'Instructor') {
            const instructorResult = await executeQuery(`
                SELECT IsExternal FROM Instructors WHERE ID = ${user.ID}
            `);
            if (instructorResult.recordset.length > 0) {
                additionalInfo.IsExternal = instructorResult.recordset[0].IsExternal;
            }
        }

        // Store user in session (exclude password)
        req.session.user = {
            ID: user.ID,
            Name: user.Name,
            Email: user.Email,
            Type: user.Type,
            ...additionalInfo
        };

        res.json({
            message: 'Login successful',
            user: req.session.user
        });

    } catch (error) {
        console.error('Login error:', error);
        res.status(500).json({ error: 'Login failed' });
    }
});

// POST /api/auth/logout
router.post('/logout', (req, res) => {
    req.session.destroy((err) => {
        if (err) {
            return res.status(500).json({ error: 'Logout failed' });
        }
        res.json({ message: 'Logout successful' });
    });
});

// GET /api/auth/me
router.get('/me', (req, res) => {
    if (!req.session || !req.session.user) {
        return res.status(401).json({ error: 'Not authenticated' });
    }
    res.json({ user: req.session.user });
});

module.exports = router;
