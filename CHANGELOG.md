# 版本變更紀錄（Changelog）

本文件記錄 **SporeVault** 的所有重要版本更新。格式參考 [Keep a Changelog](https://keepachangelog.com/zh-TW/1.1.0/)，版本號遵循語意化版本（Semantic Versioning）。

## [v1.0.2] - 2026-12-14

### 新增功能與安全隔離
- `src/core.rs` 新增同目錄 `packs/*.mfb` 外掛知識包 5 道 Fail-Closed 嚴格驗證載入器（限制單檔上限 32 MiB、最多 64 檔、欄位上限 64 KiB）。
- `SporeVault::save` 落盤 `vault.svdb` 時自動過濾 `source` 以 `pack:` 開頭的唯讀外掛紀錄，確保母庫不被外掛包污染。

## [v1.0.1] - 2026-12-02

### 容器化與跨平台聯動
- 新增環境變數支援（`SPOREFLOW_HTTP_ADDR`、`SPOREFLOW_BINARY_ADDR`、`SPOREVAULT_UI_ADDR`、`SPOREVAULT_DB_PATH`），未設定時維持本機 `127.0.0.1` 安全預設值。
- 新增標準 `Dockerfile` 與雙容器一鍵啟動檔 `compose.yaml`（整合 `SporeFlow + SporeVault` 與持久化 Volume），支援 Windows / macOS / Linux 跨平台直接執行 `docker compose up -d`。

### 文件
- 全面改寫 `README.zh-TW.md` 與 `README.md`：改用標準資工與資安白話清楚呈現零第三方套件供應鏈優勢、環境變數表與安裝步驟。

## [v1.0.0] - 2026-12-02

正式第一版（基準線）。

### 核心功能與規格
- **零外部依賴純 Rust 伴生語意記憶庫**：單一精簡執行檔，負責持久保存原文、標籤與向量索引，補齊 SporeFlow 重啟歸零的保存層。
- **亞毫秒級混合檢索**：透過 `:9090` 純二進位通道連動 SporeFlow，實測平均檢索耗時約 `0.6 ms`（核心運算約 `0.01 ms`）。
- **擴充同步容量**：單次向量池同步上限提升至 `31,200` 筆，預設分頁 `40` 筆。
- **CLI 與 HTTP 服務**：提供 `sporevault` 本機指令工具與 `:8081` HTTP 服務，支援 MCP 工具整合。
- **容器化與 CI**：支援 Rootless Podman 部署與 GitHub Actions 自動建置 GHCR 映像檔。

### 文件
- 統一 `README.zh-TW.md` 為台灣標準資工用語。
