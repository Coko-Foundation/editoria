FROM node:16.19.0-alpine3.16 as build-stage

RUN apk add --no-cache git make g++

ARG client_ws_min_timeout
ARG client_ws_timeout
ARG feature_book_structure
ARG feature_upload_docx_files
ARG locks_ws_url
ARG lang_switch

ENV NODE_ENV=production
ENV CLIENT_WS_MIN_TIMEOUT=$client_ws_min_timeout
ENV CLIENT_WS_TIMEOUT=$client_ws_timeout
ENV FEATURE_BOOK_STRUCTURE=$feature_book_structure
ENV FEATURE_UPLOAD_DOCX_FILES=$feature_upload_docx_files
ENV LOCKS_WS_URL=$locks_ws_url
ENV LANG_SWITCH=$lang_switch

WORKDIR /home/node/app

COPY package.json .
COPY yarn.lock .

RUN yarn install --frozen-lockfile

COPY . .

RUN yarn pubsweet build

# pull the official nginx:1.23.1 base image
# FROM nginx:1.23.1 as serve-stage

# # Set working directory to nginx resources directory
# WORKDIR /usr/share/nginx/html

# # Remove default nginx static resources
# RUN rm -rf ./*

# # copies static resources from build stage
# COPY --from=build-stage /home/node/app/_build /usr/share/nginx/html
# COPY --from=build-stage /home/node/app/node_modules/@coko/client/scripts/env.sh ./env.sh
# COPY nginx.conf /etc/nginx/conf.d/default.conf

# # containers run nginx with global directives and daemon off
# # RUN nginx -g daemon off

# ENTRYPOINT ["sh", "./env.sh"]
# CMD ["npx", "serve", "-p", "8080", "--single", "./_build"]

FROM node:18.19.0-alpine3.19

RUN npm install --global serve

WORKDIR /home/node/app

COPY --from=0 /home/node/app/_build ./_build
COPY --from=0 /home/node/app/node_modules/@coko/client/scripts/env.sh ./env.sh

RUN chown -R node:node .
USER node

ENTRYPOINT ["sh", "./env.sh"]
CMD ["npx", "serve", "-p", "8080", "--single", "./_build"]