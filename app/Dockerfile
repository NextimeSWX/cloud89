# Etape 1 : Build & Dépendances
FROM node:22-alpine AS builder
WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

# Etape 2 : Image finale minimale et sécurisée
FROM node:22-alpine AS runner
WORKDIR /app

# Sécurité EX-11 : On utilise l'utilisateur 'node' non-privilégié au lieu de root
## 'node' a un UID 1000
USER node

COPY --chown=node:node --from=builder /app/node_modules ./node_modules
COPY --chown=node:node index.js package.json ./
 
EXPOSE 3000

ENV PORT=3000

CMD ["node", "index.js"]