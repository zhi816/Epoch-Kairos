---
name: git-sync-guardian
description: >-
  Guard version control synchronization in a multi-AI collaborative environment across dual repositories (Epoch-Kairos and Mine-RAW). Ensures pre-flight fetch checks, atomic commit-and-push operations, and conflict-free log merges.
---

# Git Sync Guardian（多 AI 協同開發與雙倉庫版本同步守護技能）

多個 AI（Claude Code、Codex、Antigravity 等）共用同一個工作目錄，非同步提交兩個倉庫：公開主倉庫 `Epoch-Kairos`（本機根目錄）與私有倉庫 `Mine-RAW`（位於 `raw/`，獨立 Git 倉庫）。各條鐵律之由來見 [`HISTORY.md`](../../../HISTORY.md)。

本檔只放每次都要遵守的鐵律與最常用的指令。其餘依需要再讀：

| 什麼時候 | 讀哪份 |
|---|---|
| 要用其他參數、腳本報錯，或要知道腳本實際做了什麼（含 Windows 與沙盒、`--log-heading`、共同作者署名、逐條暫存之細節） | [`references/scripts.md`](references/scripts.md) |
| 第一次在本專案提交，或腳本報合併衝突（SOP-3） | [`references/sop.md`](references/sop.md) |

## 一、七條鐵律

1. **提交必含推送**：`commit` 與 `push` 是同一個動作，不得把提交留在本機；回報完成時本機與遠端須對齊（`Ahead: 0`）。
2. **動工前先檢查遠端**：實質編輯或 pull 前先 fetch；遠端領先則快進或合流，分岔則三方合併，不得強制推送。
3. **兩個倉庫都要同步**：每個任務開始前執行 `status.py`，主倉庫與 Mine-RAW 皆 `Behind: 0` 才動工（落後則 `sync.py` 後再查）；本次不改 `raw/` 也一樣。兩邊的修改各自提交推送。
4. **日誌合流只追加**：`wiki/log.md` 衝突時依時間排序、保留全部條目，不得覆蓋他人紀錄；`sync` 與 `safe_commit_push` 遇只有日誌衝突時自動以 `merge_log.py` 排解。
5. **只提交自己的修改**：
   - 嚴禁 `git add -A`、`git add .`、`git commit -a`；提交前看 `git diff --stat`，只列自己改的檔案，他人的未追蹤資料夾（如 `work/`）不得加入。
   - 共用檔逐條暫存：`wiki/log.md` 只提交 `--agent` 指定代理的條目；`wiki/issues.md` 以 `--issue EK-NNN` 指定、`wiki/todo.md` 以 `--todo TD-NNN` 指定，每個編號各寫一次旗標。
   - 暫存區在你動手前已有檔案時，可能是別人暫存的，先確認歸屬。合流用 `git merge --autostash`，不把他人未提交的修改併入自己的提交。
6. **寫入日誌即提交**：
   - 追加自己的日誌條目後，同一回合內提交並推送該條目與本項工作的檔案，不必等使用者說「提交」（使用者明確要求暫緩時除外）。工作未完成或使用者要求先不提交時，先不寫日誌，進度登記於 `wiki/todo.md`。
   - 日誌一律追加於檔尾，新條目與前一條之間只留一個空行；不得讀進整份再寫回，不得改動他人條目。
   - 標題時間以 `log_time.py` 取得，不得估計；時間不合時 `stage_log.py` 會擋下（細節見 `references/scripts.md` 第 5 節）。
7. **撤回工作不刪紀錄**：不得以 `git revert`、`git reset`、`git checkout <舊提交> -- <檔案>` 回退整個提交或整份共用檔（這些指令不經防刪檢查）。只撤回內容檔，日誌、問題清單（含歸檔）、待辦保留，另追加日誌寫明撤回範圍與原因（`AGENTS.md` 第十章第 9 條）。`lint_wiki.py` 會比對 Git 歷史，找出被刪的條目與編號。

## 二、常用指令

於倉庫根目錄執行。Windows PowerShell 與沙盒環境用 `.py` 版；`.sh` 版參數相同。

```bash
# 開工前：兩個倉庫都 fetch 並列出 Ahead/Behind；落後時執行 sync.py 後再查一次
python .agents/skills/git-sync-guardian/scripts/status.py
python .agents/skills/git-sync-guardian/scripts/sync.py

# 寫日誌標題前取得臺北時間
python .agents/skills/git-sync-guardian/scripts/log_time.py

# 提交並推送：順序為「訊息、倉庫、選項、--、檔案」，只列自己的單一檔案路徑
python .agents/skills/git-sync-guardian/scripts/safe_commit_push.py "fix(wiki): <說明>" main --agent "<代理名稱>" --log-heading "## [YYYY-MM-DD HH:MM] fix | <標題> | <標籤>" --issue EK-150 --todo TD-012 -- wiki/papers/<slug>.md wiki/issues.md wiki/todo.md wiki/log.md

# raw/ 有修改時另提交一次，路徑相對於 raw/
python .agents/skills/git-sync-guardian/scripts/safe_commit_push.py "<提交訊息>" raw --agent "<代理名稱>" -- my-focus/英文論文/foo.pdf
```

`safe_commit_push` 結束時列出工作目錄中仍未提交的檔案：確認其中沒有自己的檔案，有遺漏就補上再執行一次。不要以 `tail` 截斷其輸出，以免看不到錯誤。
