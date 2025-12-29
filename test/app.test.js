/**
 * Jest Test Suite for Node.js SPA Application
 *
 * These tests verify:
 * - Server health endpoints
 * - API endpoints functionality
 * - Calculator operations
 * - Error handling
 */

const request = require('supertest');
const app = require('../src/app');

describe('Node.js SPA Application Tests', () => {

    // Health Check Tests
    describe('GET /health', () => {
        test('should return healthy status', async () => {
            const response = await request(app)
                .get('/health')
                .expect('Content-Type', /json/)
                .expect(200);

            expect(response.body).toHaveProperty('status', 'healthy');
            expect(response.body).toHaveProperty('timestamp');
            expect(response.body).toHaveProperty('uptime');
        });
    });

    // API Info Tests
    describe('GET /api/info', () => {
        test('should return application info', async () => {
            const response = await request(app)
                .get('/api/info')
                .expect('Content-Type', /json/)
                .expect(200);

            expect(response.body).toHaveProperty('name');
            expect(response.body).toHaveProperty('version');
            expect(response.body).toHaveProperty('description');
            expect(response.body).toHaveProperty('features');
            expect(Array.isArray(response.body.features)).toBe(true);
        });
    });

    // API Status Tests
    describe('GET /api/status', () => {
        test('should return server status', async () => {
            const response = await request(app)
                .get('/api/status')
                .expect('Content-Type', /json/)
                .expect(200);

            expect(response.body).toHaveProperty('server', 'running');
            expect(response.body).toHaveProperty('port');
            expect(response.body).toHaveProperty('nodeVersion');
            expect(response.body).toHaveProperty('platform');
            expect(response.body).toHaveProperty('memory');
            expect(response.body).toHaveProperty('uptime');
        });
    });

    // Calculator API Tests
    describe('GET /api/calculate/:operation/:a/:b', () => {

        describe('Addition', () => {
            test('should add two positive numbers', async () => {
                const response = await request(app)
                    .get('/api/calculate/add/5/3')
                    .expect('Content-Type', /json/)
                    .expect(200);

                expect(response.body.operation).toBe('add');
                expect(response.body.result).toBe(8);
            });

            test('should add negative numbers', async () => {
                const response = await request(app)
                    .get('/api/calculate/add/-5/3')
                    .expect(200);

                expect(response.body.result).toBe(-2);
            });
        });

        describe('Subtraction', () => {
            test('should subtract two numbers', async () => {
                const response = await request(app)
                    .get('/api/calculate/subtract/10/4')
                    .expect(200);

                expect(response.body.result).toBe(6);
            });
        });

        describe('Multiplication', () => {
            test('should multiply two numbers', async () => {
                const response = await request(app)
                    .get('/api/calculate/multiply/6/7')
                    .expect(200);

                expect(response.body.result).toBe(42);
            });

            test('should handle multiplication by zero', async () => {
                const response = await request(app)
                    .get('/api/calculate/multiply/5/0')
                    .expect(200);

                expect(response.body.result).toBe(0);
            });
        });

        describe('Division', () => {
            test('should divide two numbers', async () => {
                const response = await request(app)
                    .get('/api/calculate/divide/20/4')
                    .expect(200);

                expect(response.body.result).toBe(5);
            });

            test('should handle division by zero', async () => {
                const response = await request(app)
                    .get('/api/calculate/divide/10/0')
                    .expect(400);

                expect(response.body).toHaveProperty('error', 'Cannot divide by zero');
            });
        });

        describe('Error Handling', () => {
            test('should reject invalid operation', async () => {
                const response = await request(app)
                    .get('/api/calculate/modulo/10/3')
                    .expect(400);

                expect(response.body).toHaveProperty('error');
            });

            test('should reject invalid numbers', async () => {
                const response = await request(app)
                    .get('/api/calculate/add/abc/5')
                    .expect(400);

                expect(response.body).toHaveProperty('error', 'Invalid numbers provided');
            });
        });
    });

    // Static File Serving Tests
    describe('GET /', () => {
        test('should serve the main HTML page', async () => {
            const response = await request(app)
                .get('/')
                .expect('Content-Type', /html/)
                .expect(200);

            expect(response.text).toContain('Node.js SPA');
        });
    });

    // 404 Handler Tests
    describe('API 404 Handler', () => {
        test('should return 404 for unknown API endpoints', async () => {
            const response = await request(app)
                .get('/api/nonexistent')
                .expect('Content-Type', /json/)
                .expect(404);

            expect(response.body).toHaveProperty('error', 'API endpoint not found');
        });
    });
});
