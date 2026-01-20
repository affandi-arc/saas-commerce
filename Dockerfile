FROM rust:latest AS dev

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    pkg-config \
    libpq-dev \
    libssl-dev \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

RUN cargo install cargo-watch && \
    cargo install sqlx-cli --no-default-features --features postgres \
    
WORKDIR /usr/src/app

COPY Cargo.toml Cargo.lock ./

RUN mkdir src && echo "fn main() { println!(\"building cache...\"); }" > src/main.rs

RUN cargo build && rm -rf src

COPY . .

CMD ["cargo", "watch", "-q", "-x", "run"]

FROM debian:bookworm-slim AS prod

RUN apt-get update && apt-get install -y \
    libssl3 \
    libpq5 \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY --from=dev /usr/src/app/target/release/saas-commerce .

EXPOSE 8000
CMD ["./saas-commerce"]