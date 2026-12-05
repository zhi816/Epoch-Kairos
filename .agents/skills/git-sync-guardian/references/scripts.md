# 腳本參數與行為

由 [`../SKILL.md`](../SKILL.md) 轉來。日常提交照 `SKILL.md` 之常用指令即可；要用到其他參數、腳本報錯、或要知道腳本實際做了什麼時讀本檔。

本技能於 `scripts/` 目錄內建強健之自動化腳本，同時提供**跨平台 Python 版（`.py`）**與 **Bash 版（`.sh`）**，參數與行為完全一致。
- **Windows / PowerShell 或沙盒環境（如 Codex、Antigravity）**：**優先直接以 `python ...py` 呼叫**，無須啟動 WSL Bash 或 Git Bash，可避開沙盒攔截外部 `bash.exe` 的權限耗時。
- **沙盒 `.git` 寫入權限提醒**：`git fetch`、`git commit`、`git push` 需要寫入 `.git/`（如 `.git/FETCH_HEAD`、`.git/index.lock`）與存取網路。若沙盒預設封鎖 `.git/` 寫入，請於第一步執行 `status.py` 時一併申請 `.git` 寫入與網路權限。

## 1. 雙倉庫狀態審計
```bash
# 跨平台 Python 版（Windows PowerShell 首選）
python .agents/skills/git-sync-guardian/scripts/status.py

# Bash 版（macOS / Linux / Git Bash）
./.agents/skills/git-sync-guardian/scripts/status.sh
```
* **功能**：同時對主倉庫與 `raw/` 私有倉庫執行 `fetch`，報告當前分支、本機與遠端 commit 雜湊、領先（Ahead）與落後（Behind）數值，以及未暫存之修改檔案。
* **防靜默過期與查詢失敗保護**：若 `git fetch origin main` 失敗，會印出 Git 錯誤訊息、標示 `STALE - fetch failed` 並回傳非零代碼；若分支、ahead/behind 或 `git status` 查詢失敗，欄位會標示未知而不會假報 `0` 或 `Clean`，同樣以非零代碼結束。只有明確離線檢視時可加 `--allow-offline`，但它不會忽略本機 Git 查詢失敗。

## 2. 安全合流提取（Safe Sync & Pull）
```bash
# 跨平台 Python 版（Windows PowerShell 首選）
python .agents/skills/git-sync-guardian/scripts/sync.py

# Bash 版
./.agents/skills/git-sync-guardian/scripts/sync.sh
```
* **功能**：依序對主倉庫與 `raw/` 私有倉庫進行遠端更新檢查：
  - 若雙方一致：回報 `Already up to date`。
  - 若遠端領先且本機無新 commit：執行 `git merge --ff-only --autostash origin/main` 安全快進。
  - 若兩端分岔（Divergent）：執行 `git merge --autostash origin/main` 三方合併。
  - `--autostash` 會暫收工作目錄中其他代理尚未提交的修改，合流後放回並維持未暫存；只有 `wiki/log.md` 衝突時自動以 `merge_log.py` 排解。若日誌合併提交失敗，腳本會回報失敗並保留現況；其他衝突則警示並引導人工排解。

## 3. 原子提交並推送（Atomic Safe Commit and Push）
```bash
# 主倉庫（跨平台 Python 版，Windows PowerShell 首選）：明確列出自己的檔案；列出 wiki/log.md 時只會提交 --agent 指定代理的條目
python .agents/skills/git-sync-guardian/scripts/safe_commit_push.py "<提交訊息>" main --agent "Claude Code" -- DESIGN.md wiki/log.md

# 同時提交日誌、問題清單與待辦時：順序固定為「訊息、倉庫、選項、--、檔案」；--log-heading、--issue、--todo 皆可重複，每個編號各寫一次旗標
python .agents/skills/git-sync-guardian/scripts/safe_commit_push.py "fix(wiki): correct <slug> against its source" main --agent "Claude Code by Anthropic" --log-heading "## [YYYY-MM-DD HH:MM] fix | <標題> | <標籤>" --issue EK-150 --issue EK-151 --todo TD-012 -- wiki/papers/<slug>.md wiki/evidence/<slug>.md wiki/issues.md wiki/todo.md wiki/log.md

# 私有 raw/ 倉庫：路徑相對於 raw/
python .agents/skills/git-sync-guardian/scripts/safe_commit_push.py "<提交訊息>" raw --agent "Codex" -- my-focus/英文論文/foo.pdf

# Bash 版（參數完全相同）
./.agents/skills/git-sync-guardian/scripts/safe_commit_push.sh "<提交訊息>" main --agent "Claude Code" -- DESIGN.md wiki/log.md
```
* **功能**：
  1. 確認暫存區原本是空的（否則中止，避免帶走他人已暫存的檔案）。
  2. 只暫存 `--` 之後列出的**單一相對檔案路徑**；拒絕資料夾、絕對路徑、路徑跳脫與 pathspec magic，並用 literal pathspec 防止萬用字元展開。`wiki/log.md` 交給 `stage_log.py`、`wiki/issues.md` 交給 `stage_issues.py`（`--issue`）、`wiki/todo.md` 交給 `stage_todo.py`（`--todo`）逐條暫存。若同一代理的多個工作階段同時追加日誌，可重複傳入 `--log-heading "## [YYYY-MM-DD HH:MM] ..."` 精確挑選自己的標題，避免同代理身分造成誤暫存；被選取的條目會依時間插入暫存版，已提交條目順序不變。
  3. 確認目前分支為 `main`，先 `git fetch`，成功後才暫存與建立提交。git 指令遇到 `.git/index.lock`（另一個 git 程序暫時鎖住暫存區，例如桌面 App 之背景狀態查詢）時自動稍候重試，最多 5 次（`.py` 版每個 git 指令皆重試；`.sh` 版只在建立提交一步重試，前段步驟遇鎖即失敗但不留暫存，重跑即可，故優先用 `.py` 版）；仍失敗或其他原因導致建立提交失敗時，印出 git 訊息、還原本次暫存並以非零代碼結束，不留下已暫存未提交的檔案；排除原因後重跑即可。腳本逐行輸出，接到管線時訊息順序不錯開；呼叫者不要以 `tail` 截尾，以免看不到錯誤。提交後以 `git merge --autostash` 與遠端合流；若遠端在前置 fetch 後又前進，push 仍可能被拒，腳本會回報錯誤並保留本機提交供後續同步。
  4. 日誌衝突由 `merge_log.py` 排解；合併提交失敗會明確中止，不回報成功。推送後確認 `Ahead: 0`，並列出工作目錄中仍未提交（屬於他人）的檔案。
* 兩個倉庫都有修改時，分別執行 `main` 與 `raw` 各一次（各自列出檔案），以滿足雙倉庫一體化。
* 需要 Python 3.7 以上（僅用標準函式庫）。`.py` 版直接以當前 Python 執行並自動將標準輸出設為 UTF-8；`.sh` 版會自動依序試 `python3`、`python`、`py`，取第一個成功者。
* **Antigravity 共同作者標註（2026-11-15 依使用者偏好訂定）**：Antigravity 目前在 GitHub 上無獨立官方 User／Bot 帳號（`google-antigravity` 為組織帳號），提交主倉庫或 `raw/` 時，可於 `<提交訊息>` 結尾附帶空行與含本次實際模型型號的署名，例如 `Co-authored-by: Antigravity (Gemini 4 Hydrogen) <176961590+gemini-code-assist[bot]@users.noreply.github.com>`（括號內須與日誌一致寫明真實模型型號，不得只寫 `Gemini`），以顯示 Google 官方 Gemini 四角星共同作者圖示；日誌中的執行代理與模型型號仍須依 `AGENTS.md` 如實填寫。
* **Codex 共同作者標註（2026-11-15 依使用者確認）**：Codex 提交主倉庫或 `raw/` 時，可於 `<提交訊息>` 結尾附帶空行與含本次實際模型型號的署名，例如 `Co-authored-by: Codex (GPT-6) <267193182+codex@users.noreply.github.com>`；模型型號須與日誌一致，讓 GitHub 將共同作者連結至 Codex 帳號並顯示其頭像。

## 4. 日誌與待辦工具
```bash
# 取得日誌標題時間（臺北時間，不受本機時區影響）；寫標題前必先執行
python .agents/skills/git-sync-guardian/scripts/log_time.py

# 依條目讀取日誌最後幾筆（日誌只寫不讀，不得整份讀取）；--grep 查特定事項，-n 0 不限筆數
python .agents/skills/git-sync-guardian/scripts/log_tail.py -n 3
python .agents/skills/git-sync-guardian/scripts/log_tail.py --grep TD-004 -n 0

# 新增待辦前取得下一個編號；提交 wiki/todo.md 時由 safe_commit_push.py / .sh 的 --todo 自動調用
python .agents/skills/git-sync-guardian/scripts/stage_todo.py --next-id
python .agents/skills/git-sync-guardian/scripts/stage_todo.py TD-003 --dry-run

# 只暫存自己修改的問題條目（提交 wiki/issues.md 時由 safe_commit_push.py / .sh 的 --issue 自動調用）
python .agents/skills/git-sync-guardian/scripts/stage_issues.py EK-069 EK-070 --dry-run

# 新增問題前取得下一個編號（同時掃描 wiki/issues.md、wiki/issues/closed/ 與日誌）
python .agents/skills/git-sync-guardian/scripts/stage_issues.py --next-id

# 只暫存自己的日誌條目（--dry-run 只列出不寫入）
python .agents/skills/git-sync-guardian/scripts/stage_log.py "Claude Code" --dry-run

# wiki/log.md 在 merge 或 stash pop 時衝突：依 append-only 自動排解（只寫檔，不 git add）
python .agents/skills/git-sync-guardian/scripts/merge_log.py
```

## 5. 共用檔逐條暫存之細節

- **日誌**：`stage_log.py "<代理名稱>"` 以「HEAD 版日誌＋自己的新條目」組出提交內容，工作目錄的檔案不變，別人的條目留給他們自己提交；條目順序與條目之間的空行都跟隨工作目錄，提交後不會留下只差空行的修改。新條目與前一條之間只留一個空行（寫入 `\n## [...]`，前一條已以換行結尾）。
- **日誌時間檢查**：`stage_log.py` 擋下晚於現在 5 分鐘以上或早於現在 60 分鐘以上的自己的新條目，`safe_commit_push` 隨即還原本次暫存並中止；被擋下時修正工作目錄中自己那筆尚未提交的條目標題即可。僅在條目確實早已寫好（例如推送失敗後重試）時加 `--allow-stale-log` 放行。
- **問題清單**：`stage_issues.py` 以「HEAD 版問題清單＋指定條目的工作目錄版本」組出提交內容；未指定的條目（例如其他代理剛改成 `fixed` 的狀態）留在工作目錄。工作目錄少了已提交的條目時拒絕暫存。已結案條目只能由 `wiki-content-audit` 之 `archive_issues.py` 搬到 `wiki/issues/closed/`，它在問題清單無人修改時一次搬完並立即提交，提交時以特殊編號 `--issue ARCHIVED` 暫存（只從 HEAD 版刪去已結案且已在歸檔檔中的條目）。新編號以 `stage_issues.py --next-id` 取得（同時掃描歸檔與日誌）。
- **待辦**：`stage_todo.py` 組出提交內容；與問題清單不同，待辦完成即刪，故指定的編號若已從工作目錄刪除，即暫存其刪除。
