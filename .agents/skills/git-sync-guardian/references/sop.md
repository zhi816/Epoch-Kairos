# 標準作業程序（SOP）

由 [`../SKILL.md`](../SKILL.md) 轉來。第一次在本專案提交、或腳本報合併衝突時讀本檔。

## SOP-1：開始新任務或提取更新
1. 每個新任務在實質編輯前，執行 `python .agents/skills/git-sync-guardian/scripts/status.py`（或 `status.sh`）；該指令會 fetch 主倉庫與 Mine-RAW 兩邊。不得只查主倉庫，即使本次工作不涉及 `raw/` 也一樣。
2. 任一倉庫落後遠端時，執行 `python .agents/skills/git-sync-guardian/scripts/sync.py`（或 `sync.sh`）；腳本會檢查並同步兩邊。完成後再跑 `status.py`，確認兩邊 `Behind: 0`；fetch 或同步失敗時，先排除原因並重跑，不以舊狀態視為已更新。
3. 接手脈絡依 `AGENTS.md` 第六章第 4 節取得：`git log --oneline -10`、整份閱讀 `wiki/todo.md`，仍需細節時以 `scripts/log_tail.py` 讀日誌最後幾筆；不得整份讀取 `wiki/log.md`。

## SOP-2：完成任務並固化成果
1. 確認全專案無任何表情符號（Zero-Emoji）。
2. 在 `wiki/log.md` 結尾**追加**符合 `AGENTS.md` 規範之條目（標明執行代理、底層模型、白名單標籤與具體變更）。本項工作若完成某筆待辦，同時從 `wiki/todo.md` 刪除該條目，並於日誌寫明編號。寫入日誌後立即進行第 3 步，不等使用者指示（鐵律 6）。
3. 以 `git diff --stat` 確認哪些檔案是自己改的，再執行 `python .agents/skills/git-sync-guardian/scripts/safe_commit_push.py "<符合 Conventional Commits 格式之訊息>" main --agent "<代理名稱>" -- <自己的檔案> wiki/log.md`（或 `safe_commit_push.sh`；涉及待辦時加上 `--todo TD-NNN` 並列出 `wiki/todo.md`）；若 `raw/` 也有自己的修改，再以 `raw` 執行一次，確保兩處倉庫均推送成功。
4. 確認腳本最後列出的「仍未提交的修改」都不是自己的；若有自己的檔案遺漏，補上後再執行一次。最後再跑 `status.py`，確認主倉庫與 Mine-RAW 的 `Behind` 皆為 0。

## SOP-3：遭遇 wiki/log.md 衝突時之排解
`safe_commit_push.py` / `.sh` 與 `sync.py` / `.sh` 遇到「只有 `wiki/log.md` 衝突」時會自動呼叫 `merge_log.py` 排解。若需人工處理：
1. 檢視衝突區塊（`<<<<<<< HEAD` 與 `>>>>>>> origin/main`），或直接執行 `python .agents/skills/git-sync-guardian/scripts/merge_log.py`。
2. 提取兩側之日誌條目，依 `[YYYY-MM-DD HH:MM]` 時間戳記先後排序重新拼接。
3. 刪除所有 Git 衝突標記（`<<<<<<<`, `=======`, `>>>>>>>`）。
4. 提交合併：`git commit -m "Merge remote-tracking branch 'origin/main' into main"` 並立即 `git push origin main`。
