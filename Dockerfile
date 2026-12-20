FROM node:16-bullseye-slim AS build
WORKDIR /usr/src/app

COPY package*.json ./
COPY prisma/schema.prisma ./prisma/schema.prisma
COPY prisma/migrations ./prisma/migrations
RUN npm ci
RUN npx prisma generate
COPY tsconfig.json ./
COPY src ./src
RUN npm run build

FROM node:16-bullseye-slim
WORKDIR /usr/src/app

COPY --from=build /usr/src/app/package*.json ./
COPY --from=build /usr/src/app/node_modules ./node_modules
COPY --from=build /usr/src/app/dist ./dist
COPY --from=build /usr/src/app/prisma/schema.prisma ./prisma/schema.prisma
COPY --from=build /usr/src/app/prisma/migrations ./prisma/migrations

EXPOSE 3000

CMD ["npm", "start"]