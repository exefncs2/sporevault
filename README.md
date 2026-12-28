# SporeVault

**Zero-dependency pure-Rust local vector & log store paired with [SporeFlow](https://github.com/exefncs2/sporeflow) — portable across Linux, Windows, macOS, and Docker.**

[English](./README.md) | [繁體中文](./README.zh-TW.md) | [AI / Agent Index (`llms.txt`)](./llms.txt) | [SporeFlow (Engine)](https://github.com/exefncs2/sporeflow) | [SporeGuard (Log IDS)](https://github.com/exefncs2/sporeguard) | [SporeDesk (P2P Remote)](https://github.com/exefncs2/sporedesk)

![SporeVault Web UI](./docs/sporevault-preview.png)

---

## 1. Overview & Security Design

While [SporeFlow](https://github.com/exefncs2/sporeflow) provides a fast in-memory read-only (`mprotect`) vector comparison engine, its memory resets on restart and only returns numeric vector IDs.

**SporeVault** provides the persistent storage layer, query CLI, and local web dashboard:
- **Zero Third-Party Crates (`0` Supply-Chain Dependencies)**: Built 100% with the Rust standard library (`std`). Compiles into a single `~610 KB` native binary on **Linux, Windows, and macOS** with zero external crate CVE exposure.
- **Immutable Sequential IDs & Atomic Persistence**: Locks sequential IDs (`#0, #1, ...`) and millisecond timestamps on write via atomic temp-file rename (`vault.svdb`), maintaining a strict 1:1 index mapping with SporeFlow's vector pool.
- **Cluster Partitioning, `#hashtag` Filtering & Mini `SELECT`**: Supports logical clusters (e.g., `rust-code`, `docs`, `security-baseline`, `security-alert`), `#hashtag` tags, lightweight filter expressions (`SELECT * WHERE cluster=docs id>=10 LIMIT 20`), and server-side pagination.

---

## 2. Architecture, Configuration & Boundaries

| File | Responsibility |
| :--- | :--- |
| [src/config.rs](./src/config.rs) | 128D constants, `SPVDB003` binary header, batch sync cap (`31,200` records), and environment variable configuration. |
| [src/core.rs](./src/core.rs) | Atomic single-file storage (`vault.svdb`), millisecond timestamps, automatic cluster tagging, and `:9090` binary TCP client. |
| [src/main.rs](./src/main.rs) | CLI commands, mini-`SELECT` filter parser, and localhost-bound (`127.0.0.1:8081`) HTTP UI & JSON API. |
| [Dockerfile](./Dockerfile) / [Containerfile](./Containerfile) | Multi-stage Fedora 45 container build for Docker and Podman. |
| [compose.yaml](./compose.yaml) | One-command cross-platform Docker Compose stack launching **SporeFlow + SporeVault** together. |

### Environment Variables

| Variable | Default | Purpose |
| :--- | :--- | :--- |
| `SPOREFLOW_HTTP_ADDR` | `127.0.0.1:8080` | SporeFlow HTTP pool sync endpoint (`sporeflow:8080` in Compose) |
| `SPOREFLOW_BINARY_ADDR` | `127.0.0.1:9090` | SporeFlow raw binary query socket (`sporeflow:9090` in Compose) |
| `SPOREVAULT_UI_ADDR` | `127.0.0.1:8081` | Bind address for SporeVault Web UI & REST API |
| `SPOREVAULT_DB_PATH` | `~/.local/share/sporevault/vault.svdb` | Path to persistent `.svdb` file |

### Honest Scope
- **Good fit**: Sub-millisecond local log/note/code retrieval for AI agents and host security monitoring (SporeGuard).
- **Not a replacement for**: Full relational databases (no SQL `JOIN`s) or distributed multi-million-vector clusters (single sync batch up to `31,200` records).

---

## 3. Quick Start

### Option A: One-Command Full Stack via Docker Compose (Windows / macOS / Linux)

Starts both **SporeFlow** and **SporeVault** with persistent storage, bound strictly to `127.0.0.1` on the host:

```bash
docker compose up -d
```

Open **`http://localhost:8081`** in your browser.

### Option B: Native Binary Build (Linux / Windows / macOS)

```bash
# 1. Start SporeFlow engine
docker run -d --name sporeflow -p 127.0.0.1:8080:8080 -p 127.0.0.1:9090:9090 ghcr.io/exefncs2/sporeflow:latest --web

# 2. Build SporeVault natively (zero external crates)
cargo build --release

# 3. Ingest files, run sub-millisecond queries, or start the Web UI
./target/release/sporevault ingest ./my-notes
./target/release/sporevault query "#security-alert"
./target/release/sporevault ui
```

**All Rights Reserved** — 個人自用與展示專案（未授權商業使用、修改或再散佈，不接受外部 PR 或維護請求）。

## Disclaimer（免責聲明）

本專案依「現況（AS IS）」提供，不附帶任何明示或默示之擔保（包括但不限於適售性、特定用途適用性或無侵權保證）。任何因檢視、編譯、測試或使用本專案所導致之直接、間接、附帶或資料遺失等損害，作者概不承擔任何法律或賠償責任。
