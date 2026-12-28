# SporeVault — Multi-stage Fedora 45 build (zero external Rust crates)
# 標準 Dockerfile（與 Containerfile 同步，讓 docker build . 免加 -f 直接可用）
FROM registry.fedoraproject.org/fedora:45 AS builder
RUN dnf install -y --setopt=install_weak_deps=False rust cargo gcc glibc-devel && dnf clean all
WORKDIR /build
COPY Cargo.toml ./
COPY src ./src
RUN cargo build --release

FROM registry.fedoraproject.org/fedora-minimal:45
LABEL org.opencontainers.image.title="SporeVault"
LABEL org.opencontainers.image.description="Zero-dependency pure-Rust local vector & log store paired with SporeFlow :9090"
LABEL org.opencontainers.image.source="https://github.com/exefncs2/sporevault"
LABEL org.opencontainers.image.licenses="LicenseRef-Proprietary"
COPY --from=builder /build/target/release/sporevault /usr/local/bin/sporevault
VOLUME ["/data"]
EXPOSE 8081
ENTRYPOINT ["/usr/local/bin/sporevault"]
CMD ["ui"]

LABEL app.owner="felix"
LABEL app.project="sporevault"
LABEL app.role="shared-infra"
LABEL app.retention="keep"
