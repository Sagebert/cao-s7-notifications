FROM node:24.20.0-bookworm-slim

WORKDIR /app
ENV NODE_ENV=production

COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force

COPY --chown=node:node src ./src
COPY --chown=node:node scripts ./scripts
COPY --chown=node:node contracts ./contracts

USER node
EXPOSE 3006
# Lee el mismo .env montado en /app/.env, incluyendo valores entre comillas.
HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
    CMD node -e "process.loadEnvFile('/app/.env');fetch('http://127.0.0.1:'+process.env.PORT+'/health',{signal:AbortSignal.timeout(4000)}).then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"

# Notifications no necesita migraciones; utiliza el SMTP del .env.
CMD ["node", "scripts/service.ts", "start"]
