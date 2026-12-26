FROM node:26-alpine AS base
RUN npm install -g pnpm@12.31.0

# Install dependencies only when needed
FROM base AS deps
WORKDIR /app

# Install git for any git-based dependencies
RUN apk add --no-cache git

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile --ignore-scripts

# Build the application
FROM base AS builder
WORKDIR /app

COPY --from=deps /app/node_modules ./node_modules
COPY . .

ENV NODE_ENV=production
RUN ./node_modules/.bin/next build --webpack

# Production image - copy only what's needed
FROM base AS runner

LABEL org.opencontainers.image.source=https://github.com/icco/realworldsre.com
LABEL org.opencontainers.image.description="Marketing site for book"
LABEL org.opencontainers.image.licenses=MIT
WORKDIR /app

ENV NODE_ENV=production
ENV PORT=8080

RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

RUN mkdir .next && chown nextjs:nodejs .next

COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

USER nextjs

EXPOSE 8080

CMD ["node", "server.js"]
