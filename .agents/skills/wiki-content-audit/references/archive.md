# 問題歸檔：已結案條目搬到 `wiki/issues/closed/`

由 [`../SKILL.md`](../SKILL.md) 轉來。只有要執行 `archive_issues.py` 或查歸檔規則時讀本檔。

`wiki/issues.md` 只放尚未結案的問題；已結案（`fixed` / `wontfix`）的條目搬到 `wiki/issues/closed/<相對於 wiki/ 之檔案>`，一頁一檔，例如 `papers/1982-hopfield-network.md` 的舊問題在 `wiki/issues/closed/papers/1982-hopfield-network.md`。查某頁歷史一律用 `issues_for.py <slug>`，不要讀整份問題清單。

- **結案時不搬**：改成 `fixed` 或 `wontfix` 並補「處理」行即可，條目留在 `wiki/issues.md`。多個代理共用同一個工作目錄，有人剪走條目而尚未提交時，其他人提交問題清單會被 `stage_issues.py` 擋下，所以搬移不放進修正流程。
- **搬移由 `archive_issues.py` 一次做完**：先預覽，再以 `--apply --agent "<代理名稱>"` 執行。它會先 fetch，要求本機與 `origin/main` 一致、暫存區為空、`wiki/issues.md` 與 `wiki/issues/` 沒有任何未提交的修改（否則拒絕執行，等其主人提交後再來），只搬 HEAD 版已結案者，寫檔後立即提交並推送。搬移提交不寫日誌。
- **誰來搬**：總指揮或使用者指定之代理，在一批工作完成後的空檔執行；`lint_wiki.py` 於已結案未歸檔條目達 10 筆時提醒。平行 worktree 中不得執行（腳本只在 `main` 執行）。
- **歸檔只追加**：已歸檔條目不再修改（唯一例外：所連檔案改名致連結失效時，可更新連結路徑），`lint_wiki.py` 也不接受歸檔檔中出現 `open`。同一處再出問題時另開新編號並加「關聯」行。
- **改名**：頁面改名時保留轉介檔（`AGENTS.md` 第五章），歸檔檔留在舊路徑；`issues_for.py` 會順著轉介檔把新舊名字的紀錄一起列出。
