FROM node:20-alpine

WORKDIR /app

COPY package*.json ./

RUN npm install

COPY . .



RUN npx nx build quest.ph-nestjs-api

EXPOSE 8080

CMD [ "node", "dist/apps/quest.ph-nestjs-api/main.js" ]