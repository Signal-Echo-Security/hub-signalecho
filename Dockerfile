# syntax=docker/dockerfile:1.12

FROM docker.io/library/node:26.13.1-bookworm-slim@sha256:0042e17d232a87a2cd485be1da7900fca4d10a4ad11b29e9285da1d2e54798c9 AS node-base

FROM node-base AS toolchain
ADD --checksum=sha256:96a5c3ec72472c44e16042caded154ad4c5cf267ab42ed337a9aa1f501a4f735 https://registry.npmjs.org/@yarnpkg/cli-dist/-/cli-dist-4.19.0.tgz /tmp/yarn.tgz
RUN mkdir -p /opt/yarn \
    && tar -xzf /tmp/yarn.tgz --strip-components=1 -C /opt/yarn \
    && test "$(node --version)" = "v26.13.1" \
    && test "$(node /opt/yarn/bin/yarn.js --version)" = "4.19.0"

FROM toolchain AS contracts
WORKDIR /workspace/libs/signalecho-lib-contracts
COPY libs/signalecho-lib-contracts/package.json libs/signalecho-lib-contracts/yarn.lock libs/signalecho-lib-contracts/.yarnrc.yml ./
RUN node /opt/yarn/bin/yarn.js install --immutable
COPY libs/signalecho-lib-contracts/tsconfig.json ./
COPY libs/signalecho-lib-contracts/src ./src
RUN node /opt/yarn/bin/yarn.js build

FROM contracts AS api-metadata
WORKDIR /workspace/microservices/api-signalecho
COPY microservices/api-signalecho/package.json microservices/api-signalecho/yarn.lock microservices/api-signalecho/.yarnrc.yml ./

FROM api-metadata AS api-build
RUN node /opt/yarn/bin/yarn.js install --immutable
COPY microservices/api-signalecho/tsconfig.json ./
COPY microservices/api-signalecho/src ./src
RUN node /opt/yarn/bin/yarn.js build

FROM api-metadata AS api-runtime-deps
RUN YARN_ENABLE_IMMUTABLE_INSTALLS=true node /opt/yarn/bin/yarn.js workspaces focus --production \
    && mkdir -p .yarn/unplugged

FROM contracts AS web-build
WORKDIR /workspace/frontend/signalecho-app
COPY frontend/signalecho-app/package.json frontend/signalecho-app/yarn.lock frontend/signalecho-app/.yarnrc.yml ./
RUN node /opt/yarn/bin/yarn.js install --immutable
COPY frontend/signalecho-app/tsconfig.json frontend/signalecho-app/index.html frontend/signalecho-app/vite.config.mjs ./
COPY frontend/signalecho-app/src ./src
RUN VITE_SIGNAL_ECHO_COMMUNITY_LIVE=true node /opt/yarn/bin/yarn.js build

FROM node-base AS runtime
WORKDIR /workspace/microservices/api-signalecho
LABEL org.opencontainers.image.licenses="Apache-2.0"
ENV NODE_ENV=production \
    HOST=0.0.0.0 \
    PORT=8080 \
    SIGNAL_ECHO_WEB_DIST=/workspace/web

COPY --from=contracts /workspace/libs/signalecho-lib-contracts/package.json /workspace/libs/signalecho-lib-contracts/package.json
COPY --from=contracts /workspace/libs/signalecho-lib-contracts/dist /workspace/libs/signalecho-lib-contracts/dist
COPY --from=api-runtime-deps /workspace/microservices/api-signalecho/package.json /workspace/microservices/api-signalecho/.pnp.cjs /workspace/microservices/api-signalecho/.pnp.loader.mjs ./
COPY --from=api-runtime-deps /workspace/microservices/api-signalecho/.yarn/cache ./.yarn/cache
COPY --from=api-runtime-deps /workspace/microservices/api-signalecho/.yarn/unplugged ./.yarn/unplugged
COPY --from=api-build /workspace/microservices/api-signalecho/dist ./dist
COPY microservices/api-signalecho/migrations/001-community.sql ./migrations/001-community.sql
COPY --from=web-build /workspace/frontend/signalecho-app/dist /workspace/web
COPY LICENSE /usr/share/licenses/signal-echo/LICENSE

USER 1000:1000
EXPOSE 8080
ENTRYPOINT ["node", "--require=./.pnp.cjs", "--loader=./.pnp.loader.mjs"]
CMD ["dist/framework/start.js"]
