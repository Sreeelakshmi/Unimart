# Multi-stage build for Unimart Express Backend
FROM node:20-alpine AS builder

WORKDIR /app

# Copy root and server package configuration
COPY package*.json ./
COPY server/package*.json ./server/

# Install build dependencies
RUN npm install --prefix server

# Copy backend source code and shared TypeScript definitions
COPY server ./server
COPY shared ./shared

# Build backend (compiles TypeScript to dist/server/src/index.js)
RUN npm run build --prefix server

# Production runtime stage
FROM node:20-alpine AS runner

WORKDIR /app

ENV NODE_ENV=production
ENV PORT=4000

# Copy root and server package configuration
COPY package*.json ./
COPY server/package*.json ./server/

# Install only production dependencies
RUN npm install --prefix server --omit=dev

# Copy compiled JavaScript output from builder
COPY --from=builder /app/server/dist ./server/dist

EXPOSE 4000

CMD ["npm", "run", "start", "--prefix", "server"]
