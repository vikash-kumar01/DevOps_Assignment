
# Use a small Node.js base image
FROM node:18-alpine

# Create non-root user
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Set working directory
WORKDIR /usr/src/app

# Copy package manifests
COPY package*.json ./

# Install dependencies
RUN npm ci --omit=dev

# Copy source code
COPY . .

# Switch to non-root user
USER appuser

# Expose app port
EXPOSE 3000

# Start the app
CMD ["node", "app.js"]

