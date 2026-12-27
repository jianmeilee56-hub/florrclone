
FROM node:22-bookworm

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    cmake \
    git \
    curl \
    ca-certificates \
    python3 \
    libsqlite3-dev \
    libssl-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .

RUN npm run verify:reference && \
    npm run protocol:check && \
    cmake -S . -B build/world/native \
      -DCMAKE_BUILD_TYPE=Release \
      -DBUILD_TESTING=OFF && \
    cmake --build build/world/native \
      --target world_host --parallel 2

ENV WORLD_PREVIEW_HOST=0.0.0.0

EXPOSE 10000

CMD ["sh", "-c", "export WORLD_PREVIEW_PORT=${PORT:-10000}; exec npm start"]
