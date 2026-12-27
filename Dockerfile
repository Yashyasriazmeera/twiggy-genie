FROM node:24-slim

WORKDIR /app

# Copy workspace manifests first for layer caching
COPY package.json package-lock.json ./
COPY backend/package.json ./backend/
COPY mcp-server/package.json ./mcp-server/
COPY frontend/package.json ./frontend/

# Install only backend + mcp-server dependencies (fast, small image)
RUN npm ci --workspace=backend --workspace=mcp-server --omit=dev --no-audit --no-fund

# Copy source code and official dataset
COPY backend ./backend
COPY mcp-server ./mcp-server
COPY dataset ./dataset

# Create persistent data directory and pre-seed official dataset
RUN mkdir -p /app/data && node backend/src/database/seed.js

ENV NODE_ENV=production
ENV MOUNT_MCP=true
ENV PORT=4000

EXPOSE 4000

CMD ["node", "backend/src/server.js"]
