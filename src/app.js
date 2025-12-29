/**
 * Node.js Express Application
 * Main server file for the Single Page Application
 *
 * This application demonstrates:
 * - Express.js server setup
 * - Static file serving
 * - REST API endpoints
 * - Health check endpoints for Kubernetes
 */

const express = require('express');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware for parsing JSON
app.use(express.json());

// Serve static files from public directory
app.use(express.static(path.join(__dirname, '../public')));

// Health check endpoint for Kubernetes liveness/readiness probes
app.get('/health', (req, res) => {
    res.status(200).json({
        status: 'healthy',
        timestamp: new Date().toISOString(),
        uptime: process.uptime()
    });
});

// API endpoint - Get application info
app.get('/api/info', (req, res) => {
    res.json({
        name: 'Node.js SPA with GitLab CI/CD',
        version: '1.0.0',
        description: 'A demonstration project for GitLab CI/CD pipelines',
        features: [
            'Express.js Server',
            'Jest Testing',
            'SonarQube Analysis',
            'Docker Containerization',
            'Kubernetes Deployment',
            'AWS EKS Integration'
        ]
    });
});

// API endpoint - Get server status
app.get('/api/status', (req, res) => {
    res.json({
        server: 'running',
        port: PORT,
        nodeVersion: process.version,
        platform: process.platform,
        memory: process.memoryUsage(),
        uptime: `${Math.floor(process.uptime())} seconds`
    });
});

// API endpoint - Calculator operations (for testing)
app.get('/api/calculate/:operation/:a/:b', (req, res) => {
    const { operation, a, b } = req.params;
    const numA = parseFloat(a);
    const numB = parseFloat(b);

    if (isNaN(numA) || isNaN(numB)) {
        return res.status(400).json({ error: 'Invalid numbers provided' });
    }

    let result;
    switch (operation) {
        case 'add':
            result = numA + numB;
            break;
        case 'subtract':
            result = numA - numB;
            break;
        case 'multiply':
            result = numA * numB;
            break;
        case 'divide':
            if (numB === 0) {
                return res.status(400).json({ error: 'Cannot divide by zero' });
            }
            result = numA / numB;
            break;
        default:
            return res.status(400).json({ error: 'Invalid operation. Use: add, subtract, multiply, divide' });
    }

    res.json({
        operation,
        operands: { a: numA, b: numB },
        result
    });
});

// Main route - Serve the SPA
app.get('/', (req, res) => {
    res.sendFile(path.join(__dirname, '../public/index.html'));
});

// 404 handler for API routes
app.use('/api/*', (req, res) => {
    res.status(404).json({ error: 'API endpoint not found' });
});

// Catch-all route for SPA - redirect to index.html
app.get('*', (req, res) => {
    res.sendFile(path.join(__dirname, '../public/index.html'));
});

// Error handling middleware
app.use((err, req, res, next) => {
    console.error('Error:', err.message);
    res.status(500).json({
        error: 'Internal Server Error',
        message: process.env.NODE_ENV === 'development' ? err.message : undefined
    });
});

// Start server only if not in test mode
if (process.env.NODE_ENV !== 'test') {
    app.listen(PORT, () => {
        console.log(`Server is running on http://localhost:${PORT}`);
        console.log(`Health check available at http://localhost:${PORT}/health`);
        console.log(`API info available at http://localhost:${PORT}/api/info`);
    });
}

// Export for testing
module.exports = app;
