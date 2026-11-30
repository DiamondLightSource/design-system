# Base stage with Node.js and pnpm
FROM node:24-trixie AS base
WORKDIR /workspaces

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    vim \
    less \
    && rm -rf /var/lib/apt/lists/*

# Keep in step with packageManager in package.json, which CI and the production image use.
# A different version here writes a second store next to the first.
RUN npm install -g pnpm@10.34.9

# Developer stage
FROM base AS developer

# uvx runs claude-sandbox install in postCreate.sh
COPY --from=ghcr.io/astral-sh/uv:0.9 /uv /uvx /usr/local/bin/
