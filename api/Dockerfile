# Build stage
FROM node:20-alpine AS builder

WORKDIR /app
COPY package*.json ./
RUN npm ci --include=dev
COPY . .
RUN npm run build

# Runtime stage
FROM node:20-alpine

WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production && npm cache clean --force
COPY --from=builder /app/dist ./dist
COPY scripts ./scripts
COPY docker-entrypoint.sh ./
RUN chmod +x docker-entrypoint.sh && dos2unix docker-entrypoint.sh || sed -i 's/\r$//' docker-entrypoint.sh

RUN addgroup -g 1001 -S nodejs && adduser -S zapserver -u 1001
RUN chown -R zapserver:nodejs /app
USER zapserver

EXPOSE 8847

ENTRYPOINT ["sh", "./docker-entrypoint.sh"]