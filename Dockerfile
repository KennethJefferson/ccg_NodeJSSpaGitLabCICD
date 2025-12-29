# Dockerfile for Node.js SPA Application
# This Dockerfile creates a production-ready container for deployment to Kubernetes

# Use official Node.js 16 as base image
FROM node:16

# Set the working directory inside the container
WORKDIR /usr/src/app

# Copy package files first (for better layer caching)
# This allows Docker to cache the npm install step if dependencies haven't changed
COPY package*.json ./

# Install production dependencies only
RUN npm install --production

# Copy application source code
COPY . .

# Expose port 3000 (default Node.js port)
EXPOSE 3000

# Set environment variable for production
ENV NODE_ENV=production

# Health check for container orchestration
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD node -e "require('http').get('http://localhost:3000/health', (r) => r.statusCode === 200 ? process.exit(0) : process.exit(1))"

# Start the application
CMD ["npm", "start"]
