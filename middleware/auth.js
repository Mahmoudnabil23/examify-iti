/**
 * Authentication and role-based authorization middleware
 */

// Check if user is authenticated
function requireAuth(req, res, next) {
    if (!req.session || !req.session.user) {
        return res.status(401).json({ error: 'Authentication required' });
    }
    next();
}

// Check if user has required role(s)
function requireRole(allowedRoles) {
    return (req, res, next) => {
        if (!req.session || !req.session.user) {
            return res.status(401).json({ error: 'Authentication required' });
        }
        
        const userRole = req.session.user.Type;
        if (!allowedRoles.includes(userRole)) {
            return res.status(403).json({ error: 'Access denied. Insufficient permissions.' });
        }
        
        next();
    };
}

module.exports = { requireAuth, requireRole };
