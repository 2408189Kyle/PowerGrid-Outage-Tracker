FROM node:24-alpine

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci --omit=dev

COPY backend ./backend
COPY frontend ./frontend

ENV PORT=3002
EXPOSE 3002

CMD ["npm", "start"]
