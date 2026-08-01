FROM node:26-alpine3.24

WORKDIR /app

COPY package.json package-lock.json ./

RUN mkdir node_modules data &&\
    npm ci &&\
    chown -R node:node /app

COPY server.js .

VOLUME ["/app/data"]

EXPOSE 8080

HEALTHCHECK CMD wget --no-verbose --tries=1 --spider http://localhost:8080 || exit 1

USER node

CMD [ "node","server.js" ]
