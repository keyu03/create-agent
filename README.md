# myagent — 固定開發角色與流程 skill

從 `D:\claude\home-services` 的開發過程（605 個 commit）歸納出來的 agent 與 skill，供之後的專案沿用。
這個資料夾是**原始碼**；改這裡，再跑安裝腳本同步到全域目錄。規則正本仍在 `~/.agents/institution/`，這裡的 skill 只鎖流程與關卡。

## 目前內容（三批）

| 類型 | 名稱 | 用途 |
|---|---|---|
| agent | [dev-verifier](agents/dev-verifier.md) | 獨立驗收，唯讀，回報 PASS／FAIL／BLOCKED 與逐條證據 |
| agent | [dev-doc-keeper](agents/dev-doc-keeper.md) | 更新進度文件、檢查漏同步與進度檔上限 |
| skill | [quality-gate](skills/quality-gate/SKILL.md) | 宣告完成前的驗收關卡 |
| skill | [session-close](skills/session-close/SKILL.md) | 對話收尾清單 |
| skill | [rule-confirm](skills/rule-confirm/SKILL.md) | 業務規則確認單，確認後才實作 |
| skill | [project-init](skills/project-init/SKILL.md) | 探詢專案特殊要求，建立專案設定檔 |
| agent | [dev-implementer](agents/dev-implementer.md) | 把一項已談清楚的任務做成程式與測試，一項任務一個 commit |
| agent | [dev-ui-drafter](agents/dev-ui-drafter.md) | 每個使用端一份灰階草稿，每個畫面三種版面 |
| agent | [dev-reconciler](agents/dev-reconciler.md) | 系統數字與外部基準對帳，唯讀，差異逐筆分類 |
| skill | [feature-kickoff](skills/feature-kickoff/SKILL.md) | 功能起手：判斷前置流程、寫任務單與驗收條件、派工 |
| skill | [wireframe-abc](skills/wireframe-abc/SKILL.md) | 寫正式頁面前先出三選一草稿 |
| skill | [excel-importer](skills/excel-importer/SKILL.md) | 檔案匯入的五題、固定結構與檢查表 |
| skill | [data-fix](skills/data-fix/SKILL.md) | 正式資料修正：先看、試跑、同意、備份、執行、核對、留痕 |
| skill | [release](skills/release/SKILL.md) | 發布檢查表、部署後從外部驗證、回復方法 |
| skill | [client-brief](skills/client-brief/SKILL.md) | 給客戶的文件：五類分法、事實核對、形式跟著管道 |
| skill | [project-sdd-flow](skills/project-sdd-flow/SKILL.md) | 新專案的完整固定流程（原為全域 skill，2026-11-27 收進本 repo 並加上「先讀專案設定檔」） |
| 範本 | [verify.template.ps1](skills/project-init/verify.template.ps1) | 驗證入口空殼（已處理 PowerShell 5.1 的編碼問題） |
| 範本 | [PROJECT-PROFILE.template.md](skills/project-init/PROJECT-PROFILE.template.md) | 專案設定檔格式 |

## 怎麼串起來

```
新專案 ─ project-init ─► docs/PROJECT-PROFILE.md（特殊要求、驗證入口、覆寫）
                              │  所有 dev-* agent 開工必讀
新功能 ─ feature-kickoff ─► docs/plans/<功能>.md（範圍、驗收條件、任務）
            ├ 碰到規則 ─ rule-confirm ─► docs/rules/<規則>.md（確認後才實作）
            ├ 碰到畫面 ─ wireframe-abc ─► dev-ui-drafter ─► 使用者選版
            ├ 碰到匯入 ─ excel-importer（五題併入確認單）
            └ 一項任務派一個 dev-implementer
要對外部數字 ─ dev-reconciler ─► docs/recon/<主題>.md
實作完成 ─ quality-gate ─► 跑驗證入口 ─► dev-verifier 獨立驗收
收尾 ─ session-close ─► dev-doc-keeper 記帳 ─► 最後回覆
要上線 ─ release ─► docs/releases/<主題>.md（檢查表；資料動作另走 data-fix）
要改正式資料 ─ data-fix ─► scripts/datafix/<主題>（預設試跑）
要給客戶 ─ client-brief ─► docs/client/<主題>.md（由使用者發送）
```

## 每個專案要提供的三樣東西

1. `docs/PROJECT-PROFILE.md`（由 `project-init` 建立）
2. 單一驗證入口 `scripts/verify.ps1`（非 Windows 用 `verify.sh`；`quick`／`full`，結束碼 0 才算過）
3. 完成標準 `docs/agile/DEFINITION-OF-DONE.md`

## 安裝

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1 -DryRun
```

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1
```

會複製到 `~/.claude/agents/`、`~/.claude/skills/`、`~/.agents/skills/`（skills 兩份一起更新）。只新增或更新本 repo 裡同名的檔案，不動其他檔案。新開的工作階段才會載入。

## 修改 skill 的規矩

照 `writing-skills`：先跑沒有 skill 的基準情境、再改、再帶 skill 重測。測試情境與結果記在 [tests/scenarios.md](tests/scenarios.md)。

## 尚未建立

- 擴充包：某項特殊要求在第二個專案出現時才建立（例如 `i18n`）
- skill 在一般對話中會不會自動啟動，尚未觀察
