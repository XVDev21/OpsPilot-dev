FROM node:24-bookworm-slim

WORKDIR /app
RUN chown node:node /app
USER node
COPY --chown=node:node package.json package-lock.json ./
RUN npm ci
COPY --chown=node:node . .

CMD ["npm", "exec", "--no", "--", "next", "dev", "--turbopack", "--hostname", "0.0.0.0"]
