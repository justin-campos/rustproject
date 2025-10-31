FROM fleming-registry.sermesa.com.ni/fleming/rust:1.86-2 AS build

WORKDIR /app
COPY Cargo.lock Cargo.toml ./
COPY src/lib.rs src/lib.rs
RUN mkdir .cargo && cargo vendor --respect-source-config > .cargo/config.toml

COPY src/ ./src/
RUN cargo build --offline --verbose --release
FROM fleming-artifact.internal.inss.org/library/debian:12.11-slim
RUN apt-get update -y && apt-get install -y openssl=3.* --no-install-recommends && rm -rf /var/lib/apt/lists/*

COPY --from=build /app/target/release/server /app/server
EXPOSE 8080/tcp
CMD ["/app/server"]