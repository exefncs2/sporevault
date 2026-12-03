# SporeVault（繁體中文說明）

**零第三方套件依賴的純 Rust 輕量向量與日誌儲存庫（持久保存 · 標籤分群過濾 · 支援 Windows / macOS / Linux 原生與 Docker 執行）**

[English](./README.md) | [繁體中文](./README.zh-TW.md) | [AI / Agent 索引 (`llms.txt`)](./llms.txt) | [SporeFlow（向量引擎）](https://github.com/exefncs2/sporeflow) | [SporeGuard（日誌巡檢）](https://github.com/exefncs2/sporeguard) | [SporeDesk（P2P 遠端中樞）](https://github.com/exefncs2/sporedesk)

![SporeVault 網頁管理介面](./docs/sporevault-preview.png)

---

## 一、這是什麼？解決什麼問題？（背景與設計定位）

[SporeFlow](https://github.com/exefncs2/sporeflow) 是純記憶體唯讀鎖定的高速向量比對引擎，重開機後記憶體資料即清空，且僅回傳向量編號（ID）。

**SporeVault** 是搭配它的**持久化儲存庫與查詢介面**，聚焦於極簡與供應鏈安全：
- **零第三方套件（Zero Supply-Chain Risk）**：`Cargo.toml` 外部套件依賴數為 **`0`**，100% 僅使用 Rust 標準函式庫（`std`），單一編譯執行檔約 `610 KB`，完全免除第三方開源套件爆出 CVE 漏洞的風險，且可直接原生編譯於 **Linux、Windows 與 macOS**。
- **不可變遞增 ID 與原子寫入**：每筆紀錄寫入時即鎖定唯一遞增編號（`#0, #1, #2...`）與毫秒級時間戳（`YYYY-MM-DD HH:MM:SS.mmm` UTC+8），並透過暫存檔原子置換（Atomic Rename）寫入 `vault.svdb`，確保與 SporeFlow 記憶體向量池一對一精準對應。
- **分類群組（Cluster）＋ `#hashtag` 標籤 ＋ 簡易條件篩選**：參考資料倉儲分區剪枝概念，支援依類別（如 `rust-code`、`docs`、`security-baseline`、`security-alert`）或 `#hashtag` 標籤快速過濾，亦支援簡易語法（如 `SELECT * WHERE cluster=docs id>=10 LIMIT 20`）與伺服器端分頁。

---

## 二、實際程式碼結構、環境變數與適用限制

### 1. 檔案職責對照

| 檔案路徑 | 實際實作內容 |
| :--- | :--- |
| [src/config.rs](./src/config.rs) | 定義 128 維向量常數、`SPVDB003` 二進位檔案格式標頭、單次同步上限（`31,200` 筆）與環境變數讀取邏輯。 |
| [src/core.rs](./src/core.rs) | 實作單檔原子讀寫（`vault.svdb`）、毫秒時間戳格式化、自動檔案分類、`#hashtag` 標籤解析，以及對接 SporeFlow `:9090` 的二進位 TCP 用戶端。 |
| [src/main.rs](./src/main.rs) | 實作 CLI 指令集、簡易 `SELECT` 條件解析器，以及預設僅綁定 `127.0.0.1:8081` 的本機網頁管理介面與 JSON API。 |
| [Dockerfile](./Dockerfile) / [Containerfile](./Containerfile) | Fedora 45 多階段容器建置檔（同時支援 Docker 與 Podman）。 |
| [compose.yaml](./compose.yaml) | **跨平台一鍵啟動檔**：同時拉起 `SporeFlow` 與 `SporeVault` 雙容器並掛載持久化資料卷。 |

### 2. 環境變數設定（支援本機原生與 Docker Compose 雙模式）

預設無須設定任何環境變數即可在本機以 `127.0.0.1` 安全運行；在 Docker Compose 容器網路內則可透過環境變數指定服務位址：

| 環境變數 | 本機預設值 | 說明 |
| :--- | :--- | :--- |
| `SPOREFLOW_HTTP_ADDR` | `127.0.0.1:8080` | SporeFlow 向量池同步 HTTP 位址（Compose 內設為 `sporeflow:8080`） |
| `SPOREFLOW_BINARY_ADDR` | `127.0.0.1:9090` | SporeFlow 二進位高速查詢位址（Compose 內設為 `sporeflow:9090`） |
| `SPOREVAULT_UI_ADDR` | `127.0.0.1:8081` | SporeVault 網頁與 API 監聽位址 |
| `SPOREVAULT_DB_PATH` | `~/.local/share/sporevault/vault.svdb` | 資料庫單檔儲存路徑 |

### 3. 誠實的適用邊界與限制

- **適合場景**：個人本機程式碼／筆記／系統日誌（如 SporeGuard 資安事件）的毫秒級關鍵片段檢索，或作為 AI Agent 的本機低延遲知識快篩層。
- **不適合場景**：並非用來取代關聯式資料庫（不支援 SQL `JOIN` 或交易鎖定）或分散式百萬級向量資料庫；單次同步上限為 `31,200` 筆紀錄。

---

## 三、正式安裝與使用方式

### 方式 A：Docker Compose 一鍵啟動整套引擎（Windows / macOS / Linux 最推薦）

不需安裝 Rust，直接在同一網路內啟動 **SporeFlow（向量引擎）＋ SporeVault（儲存庫與網頁介面）**，且對外僅綁定宿主機 `127.0.0.1`：

```bash
docker compose up -d
```

啟動後開啟瀏覽器前往 **`http://localhost:8081`** 即可新增筆記、檢視分類群組與執行毫秒級檢索。

### 方式 B：本機原生編譯執行（Linux / Windows / macOS 皆支援）

```bash
# 1. 先啟動 SporeFlow 向量引擎容器
docker run -d --name sporeflow -p 127.0.0.1:8080:8080 -p 127.0.0.1:9090:9090 ghcr.io/exefncs2/sporeflow:latest --web

# 2. 原生編譯 SporeVault（零外部套件，秒級編譯完成）
cargo build --release

# 3. 匯入資料夾、命令列搜尋與啟動本機網頁介面
./target/release/sporevault ingest ./my-project
./target/release/sporevault query "#security-alert"
./target/release/sporevault ui   # 開啟 http://127.0.0.1:8081/
```

授權條款：MIT License（`SPDX-License-Identifier: MIT`）。

---
**All Rights Reserved** — 個人自用與展示專案（未授權商業使用、修改或再散佈，不接受外部 PR 或維護請求）。
