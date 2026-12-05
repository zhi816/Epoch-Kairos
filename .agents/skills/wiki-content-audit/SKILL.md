---
name: wiki-content-audit
description: >-
  Prepare, write, revise, and verify evidence-grounded Epoch-Kairos wiki paper and concept pages using primary sources. Use from the start of an ingest or wiki-writing task, or for a requested fact-check; after writing, review macro first and then micro, checking for attractor bias. Not for routine style-only edits.
---

# Wiki Evidence-Based Authoring and Audit（知識內容撰寫與證據查核）

## 目標與優先順序

本 Skill **先在寫入前建立證據基礎，再在完成後逐項核對**；不是只供事後驗收。讓每個進入 Wiki 的事實主張都能追溯至來源，並保留原研究的條件、限制與證據歸屬。不得憑記憶補足原文沒有提供的數字、機制、公式、因果關係或模型細節；「沒有找到錯誤」不等於「已證明正確」。

取捨順序：**來源可追溯、事實與歸因正確、涵蓋範圍完整、表述清楚**。先遵守專案根目錄 `AGENTS.md`；其中的 `raw/` 唯讀、標籤、年份、公式、連結與日誌規範同樣適用。

## 使用時機與權限

- 使用者要求收錄來源、撰寫或更新 Wiki 論文／概念頁時，從**起草前**使用寫作模式；不要等頁面寫完才載入查核原則。收錄新論文的整體順序依 [`paper-pipeline`](../paper-pipeline/SKILL.md)：本 Skill 是其 S3（證據表）、S4（論文頁，骨架見該 Skill 之 `references/paper-page-template.md`）與 S6（核對與核實狀態）。要求審查或事實校正既有頁面時，使用查核模式。一般文句潤飾、單純格式 lint 不需要啟用本 Skill。
- 寫作模式只修改使用者指定或依 `AGENTS.md` 收錄流程必需的 Wiki／展示檔。僅要求審查時，不修改論文頁、概念頁或原始資料。`raw/` 永遠唯讀；批量改動遵守 `AGENTS.md` 的審核與版本控管規則。
- 開始任何實質修改前，依 `AGENTS.md` 和 `.agents/skills/git-sync-guardian/` 執行遠端預檢；不提交時不自行建立 commit 或 push。
- **先讀 [`references/common-errors.md`](references/common-errors.md)**：由 197 筆已結案問題歸納之十二類常見錯誤與檢查方法。寫作模式在起草前讀，查核模式在開始前讀；兩種模式的微觀審核都依其末節〈速查〉逐項自問。

## 依工作分步讀取

本檔只放兩種模式共用之原則、來源、判定與交付格式。各模式之步驟在 `references/`，**做到哪一步才讀哪一份，但該讀的那份須整份讀完**：

| 工作 | 何時讀 | 讀哪份 |
|---|---|---|
| 寫作模式：收錄、撰寫或修訂論文頁、概念頁、證據表，修正 `wiki/issues.md` 之問題 | 起草前 | [`references/writing.md`](references/writing.md)（第 1 至 5 步；其他 Skill 所稱「寫作模式第 N 步」即此） |
| 兩階段驗證與共用核對標準（含吸引子） | 寫作模式草稿完成後（第 4 步）；查核模式開始時 | [`references/checks.md`](references/checks.md) |
| 查核模式：審查或事實校正既有頁面 | 開始查核前 | [`references/audit.md`](references/audit.md) |
| 搬移已結案問題到 `wiki/issues/closed/` | 要執行 `archive_issues.py` 時 | [`references/archive.md`](references/archive.md) |

## 證據來源

依待查主張選用能直接支持它的第一手來源，並記下版本與精確位置：

1. 論文自身的方法或結果：優先用該研究的原始論文、正式出版版本、補充資料及勘誤；`raw/` 中的 PDF 可作封存版本。若頁面引用預印本而正式版已有差異，分別核對並明示採用版本。
2. 後續成果：查該後續研究本身，不可用早期論文替後來的工具、臨床結果或性能背書。
3. 獎項、期刊書目、監管核准等機構事實：使用相應官方紀錄；DOI 書目資料依 `AGENTS.md` 的 Crossref 規範核對。
4. 綜述或新聞可用來找線索或說明脈絡，不能取代原始研究來證明該研究的數值、方法或發現。

若原文、補充資料或正式版本無法取得，明確記為「未能核實」並說明缺少什麼。不得以摘要代替全文來確認表格數字、方法細節或未在摘要陳述的限制；不得把搜尋不到寫成原文不存在的確證。

## 判定

使用一致判定，避免用籠統的「正確／錯誤」涵蓋不同問題：

- **符合來源**：已找到直接支持的來源與位置。
- **原文不符**：來源有明確相反證據。
- **原文未支持**：目前引用來源沒有支持該主張；除非完成必要來源搜尋，不可宣稱已證明其不存在。
- **過度表述**：方向大致有據，但確定性、因果性或適用範圍超出證據。
- **歸因／版本錯置**：把他篇、後續研究、不同版本、作者或獎項歸給錯誤對象。
- **未能核實**：來源無法取得、版本不明或資料本身有歧義。

## 交付與日誌

寫作模式先交代新增／更新檔案、採用來源與未決事項；查核模式先交代查核範圍與完成度，再列有問題或未決的項目。兩種模式都要交代兩階段驗證的結果：宏觀審核發現並修正了什麼、微觀審核查到哪些類型的吸引子及如何處理；沒有發現時寫明檢查範圍，不寫成保證。每個查核發現至少提供：

`檔案與位置｜目前主張｜判定｜第一手來源與頁／節／表／圖｜問題原因｜建議修正或待補資料`

使用可直接開啟的來源連結或專案相對路徑。只列已實際核對的證據；若抽查，寫明抽查檔案／段落與未檢查範圍。不得以「全庫正確」、「全面通過」或類似措辭描述局部工作。已確認無誤的項目可在覆蓋摘要中概述，不必把它們寫成無限延伸的保證。

寫作模式依實際工作，使用 `AGENTS.md` 規定的動作詞彙追加 `ingest`、`update` 或 `fix` 日誌；查核模式追加 `audit` 日誌。各筆如實載明執行代理、實際模型版本、操作範圍、主要來源與未決限制；日誌維持 append-only。勿把審查紀錄寫成未做的修復。

## 檢查腳本

皆只用 Python 標準函式庫（3.7 以上），於倉庫根目錄執行：

- `python .agents/skills/wiki-content-audit/scripts/lint_wiki.py`：機械檢查 Frontmatter、標籤白名單、概念雙向對應、`published` 之網頁目錄、Emoji、連結、公式（中文、化學式正體、長公式斷行）、控制字元（多半是 shell 吃掉 LaTeX 反斜線）、日誌標題、`card_line` 封面斷行、證據表未列出數字之列、`verification` 與問題清單及證據表之一致性、問題清單與歸檔之格式與編號、「關聯」編號，以及比對 Git 歷史確認曾提交之日誌條目與問題編號仍在（`AGENTS.md` 第十章第 9 條）。`--errors-only` 只顯示錯誤。ERROR 必須修正；WARN 為啟發式提醒，須人工判斷；日誌舊條目之問題只列為 WARN。
- `python .agents/skills/wiki-content-audit/scripts/issues_for.py <slug>`：列出某頁之未結問題、已歸檔舊紀錄（含改名前的舊名字）與相關待辦；`--open` 不列歸檔，`--list` 只列標題。
- `python .agents/skills/wiki-content-audit/scripts/archive_issues.py [--apply --agent "<代理名稱>"]`：搬移已結案條目並立即提交推送（[`references/archive.md`](references/archive.md)）。
- `python .agents/skills/wiki-content-audit/scripts/crossref_check.py [slug ...]`：向 Crossref 比對年份、作者姓氏與期刊名稱；不帶參數時查全部論文頁。只能確認書目，不能確認內容。
