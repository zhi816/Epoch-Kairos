# AGENTS.md - Epoch-Kairos（人類群星閃耀時）維護手冊

> **專案核心精神**：
> 「在漫長的時間長河（Chronos）中，唯有那些改變人類文明軌跡的決定性時刻（Kairos），宛如夜空中驟然閃耀的群星。」
> 本專案以 Andrej Karpathy 的 **LLM Wiki** 模式為核心架構，建立一套能夠隨時間**持續累積、自我演進、跨領域交織**的時代里程碑論文與個人研究關注知識庫。
> **格式硬性規範**：全專案文件、日誌、卡片與代碼中，嚴格禁止使用任何表情符號（Emoji）。

---

## 入口速查

> 本節為索引，細則以各章與各 Skill 為準（2026-12-04 新增）。規則之由來與討論經過見 [`HISTORY.md`](./HISTORY.md)，執行工作時無須閱讀。

**做什麼事，先讀什麼**

| 工作 | 先讀 |
|---|---|
| 接手、不知從何開始 | 第六章第 4 節：`git log --oneline -10`、整份 `wiki/todo.md` |
| 收錄或上架論文、`raw/` 出現新檔 | [`paper-pipeline`](./.agents/skills/paper-pipeline/SKILL.md)（S0 至 S10），以 `pipeline_status.py <slug>` 查進度 |
| 撰寫、修改或查核 Wiki 內容 | [`wiki-content-audit`](./.agents/skills/wiki-content-audit/SKILL.md) 與其 `references/common-errors.md`；第七章第 4 節 |
| 撰寫或修訂卡片、建置論文頁與卡片牆 | [`paper-card-writer`](./.agents/skills/paper-card-writer/SKILL.md)（`references/` 逐份讀完） |
| 解析或翻譯論文 PDF | [`paper-pdf-parser`](./.agents/skills/paper-pdf-parser/SKILL.md)、[`academic-paper-translator`](./.agents/skills/academic-paper-translator/SKILL.md) |
| 修改 `web/` 之版面、配色、字體 | [`DESIGN.md`](./DESIGN.md)（含第九章否決紀錄）與 `web/assets/css/theme.css` |
| Frontmatter 欄位與標籤 | 第七章第 1、2 節、第八章 |
| 寫日誌 | 第六章第 5 節 |
| 提交、推送、同步 | [`git-sync-guardian`](./.agents/skills/git-sync-guardian/SKILL.md)；第十章 |

**每次都要遵守**

1. 全庫禁用表情符號（Emoji）。
2. `raw/` 唯讀，不得覆寫、刪除或更名（第五章第 1 條）。
3. 書目先以 Crossref 核對；`authors` 與 `laureates` 分開；本篇結果與後續他人成果分開；強主張先登記證據表（第六章第 1 節、第七章第 4 節）。
4. `web/index.html` 與 `web/papers/` 由腳本產生，不得手改（第五章第 4 條）。
5. 只提交自己的修改，不得 `git add -A`；提交必含推送（第十章）。
6. 日誌標題時間以 `log_time.py` 取得並寫明代理與模型；寫入日誌即提交（第六章第 5 節）。
7. 未經使用者確認，不得批量修改核心檔案（第九章）。

---

## 一、參考原型與設計來源 (Design Inspirations & References)

本專案參考 Andrej Karpathy 之 LLM Wiki 架構（三層資料：`raw/`、`wiki/`、`AGENTS.md`，見第四、五章）、Evil Rabbit 之 Deimos Designer Encyclopedia 與 Shopify Editions Fall '26。各來源之網址與取用之處，2026-12-04 起記於 [`DESIGN.md`](./DESIGN.md) 第一章「參考來源」。

---

## 二、學科與色彩（Domains & Color Tokens）

> **唯一真實來源（Single Source of Truth）**：所有色碼之實際數值一律以 [`web/assets/css/theme.css`](./web/assets/css/theme.css) 之 CSS 變數為準。各學科之星光色、微光、邊框、深色重點色（`--deep-*`）、霓虹備用色（`--neon-*`）與基礎畫布色之對照表，2026-12-04 起記於 [`DESIGN.md`](./DESIGN.md) 第七章，本章只留學科鍵值。修改配色時以 `theme.css` 為主，並同步更新 `DESIGN.md` 第七章。

> **美術方向紀錄**：首頁、星圖、卡片、索引與「我的星系」等視覺方向之已定、暫定、待決與否決事項，統一記於 [`DESIGN.md`](./DESIGN.md)。設計或實作 `web/` 前須先閱讀該檔，且不得重提其「否決紀錄」所列方案。

### 1. 基礎畫布與文字色彩（源自 Deimos）
見 `DESIGN.md` 第七章「基礎畫布與文字色」（`--bg-*`、`--border-*`、`--text-*`）。

### 2. 跨學科專屬色碼（源自 Shopify Editions）
各學科分配專屬色碼與微光，用於首頁知識星圖、卡片標籤與公式光暈。Frontmatter 之 `domain` 欄位即取下表之鍵值：

| `domain` 鍵值 | 學科範疇 | 色彩意象 | CSS 變數 |
|---|---|---|---|
| `bio` | 生醫與生命科技 | 冷翠綠 | `--color-bio` / `--glow-bio` / `--border-bio` / `--deep-bio` |
| `ai` | 人工智慧、計算與數學 | 電能青 | `--color-ai` / `--glow-ai` / `--border-ai` / `--deep-ai` |
| `physics` | 物理、天文與地球科學 | 宇宙紫 | `--color-physics` / `--glow-physics` / `--border-physics` / `--deep-physics` |
| `econ` | 宏觀經濟與治理 | 香檳金 | `--color-econ` / `--glow-econ` / `--border-econ` / `--deep-econ` |
| `chem` | 化學、材料與能源 | 珊瑚橙 | `--color-chem` / `--glow-chem` / `--border-chem` / `--deep-chem` |
| `human` | 語言、心理與社會 | 玫瑰粉 | `--color-human` / `--glow-human` / `--border-human` / `--deep-human` |

> **我的關注卡片色**：`my_focus: true` 之論文，首頁卡片牆、我的星系星圖與索引、論文頁 Card 1 至 6 與長文重點色不分學科，一律用 `--color-focus`，卡內深色重點色用 `--deep-focus`（2026-11-19 使用者選定，色值見 `DESIGN.md` 第二章第 3 節與第七章）。`focus` 不是 `domain` 鍵值，不得填入 Frontmatter。

> **學科邊界**：`ai` 含純數學與計算理論；`physics` 含地球科學與氣候物理（生態與生物多樣性歸 `bio`、氣候政策歸 `econ`、能源技術歸 `chem`）；`human` 收語言學、心理與行為、社會與文化研究（研究大腦機制之神經科學仍歸 `bio`，經濟學、政治與治理仍歸 `econ`）。條目同時涉及多個學科時，`domain` 取其主要研究方法與貢獻所在，其餘以 `domain_tags` 跨色系標註。

---

## 三、LaTeX 數學與物理公式極致適配準則 (LaTeX Mathematical Excellence Standard)

> **最高優先級核心技術指標**：本知識庫以「完美適配 LaTeX 數學/物理/工程符號」為絕對重點。全站一律採用標準 KaTeX 向量排版，嚴禁使用低解析度圖片替代公式。 原文沒有公式的研究不得為了湊公式而自編（見第七章第 3 節 Card 3 之例外）。

1. **行內公式 (Inline Math)**：
   - 採用單錢字號 `$...$` 封裝（例如：能量動量關係 `$E^2 = p^2 c^2 + m^2 c^4$`）。
   - 必須確保垂直對齊正文文字基線，避免文字跳動。
   - **化學元素與離子一律使用正體**：須寫作 `$\mathrm{Na}^+$`、`$\mathrm{Ca}^{2+}$`，嚴禁寫作 `$Na^+$`（後者會被 KaTeX 排為斜體變數 $N$ 乘以 $a$，為典型錯誤）。
   - **金額須轉義**：正文出現貨幣金額時一律寫作 `\$` 或改用「美元」字樣，避免與行內公式之錢字號衝突導致全段解析錯亂。
2. **區塊公式 (Display Block Math)**：
   - 採用雙錢字號 `$$...$$` 獨立成段展示（例如：膜電位 Hodgkin-Huxley 微分方程、Transformer 自注意力權重矩陣）。
   - 水平垂直居中展示，字型清晰平滑。
   - 長公式強制使用 `\begin{aligned} ... \end{aligned}` 進行等號對齊與斷行。
3. **網頁防溢出 (Responsive Math Container)**：公式容器之水平捲動設定，2026-12-04 起記於 [`DESIGN.md`](./DESIGN.md) 第五章第 3 節。
4. **公式容器外觀 (Editorial Math Aesthetics)**：卡片內公式框之深色下沉底與學科微光、長文公式不加框，2026-12-04 起記於 `DESIGN.md` 第五章第 3 節。

---

## 四、系統架構（Three Layers + Presentation）

本專案由嚴格的三層結構與一個前端展示層組成：

```text
Epoch-Kairos/
├── AGENTS.md                  # 【第三層：Schema】本規範文件，指導 AI 如何維護與擴充知識庫
├── README.md                  # 專案介紹與 GitHub Pages 瀏覽入口說明
├── DESIGN.md                  # 美術方向紀錄（已定、待決與否決之視覺決策）
├── HISTORY.md                 # 專案演進紀錄（規則與美術之演進經過；不隨對話載入，現行規則仍以本檔與 DESIGN.md 為準）
├── .agents/skills/            # 專屬 Skill 正本（見第六章開頭之 Skill 一覽）
├── .claude/skills/            # 供 Claude Code 載入之轉介檔，內容指向 .agents/skills/ 正本
├── .github/workflows/pages.yml # GitHub Pages 自動發布（web/ 有變動之推送觸發；web/prototypes/ 不上站）
├── docs/screenshots/          # README 展示用靜態截圖（不上站）
├── tools/                     # 建置腳本（不隨 GitHub Pages 公開）
│   ├── build_home.py          # 自 wiki/ Frontmatter 與已提交之卡片檔產生 web/index.html（知識星圖與卡片牆首頁）
│   ├── home_template.html     # 首頁 HTML 範本（資料由 build_home.py 內嵌）
│   ├── build_paper_prototype.py # 自 wiki/cards/ 與 wiki/papers/ 產生論文頁 web/papers/<slug>/index.html，附自我檢查
│   ├── paper_template.html    # 論文頁 HTML 範本（樣稿「論文頁 F」；論文頁之卡片、長文與切換互動之樣式與程式皆內嵌於此）
│   ├── wiki_redirects.py      # 辨識舊路徑轉介檔（第五章第 2 條），供建置與檢查腳本共用
│   └── tests/                 # 建置與流程腳本之回歸測試（python -m unittest discover -s tools/tests）
│
├── raw/                       # 【第一層：Raw Sources】原始資料層（不可變，Immutable）
│   ├── my-focus/              # 【使用者專屬關注區】存放個人精選研究、私人筆記與核心關注資料（含私有索引 my-index.md）
│   └── (存放論文原始摘要、筆記草稿、新聞、外部文獻剪藏)
│
├── wiki/                      # 【第二層：The Wiki】知識庫核心層（由 AI 讀寫與維護）
│   ├── index.md               # 內容目錄索引（Content Catalog，按年份與領域組織）
│   ├── log.md                 # 時間流水帳日誌（Append-only，記錄所有操作）
│   ├── issues.md              # 內容問題清單（只放尚未結案之查核發現，見第七章第 4 節）
│   ├── issues/closed/         # 已結案問題之歸檔（一頁一檔，路徑對應 wiki/ 下之頁面，只追加）
│   ├── todo.md                # 待辦清單（交接事項、未完成任務、待使用者確認之工作，見第七章第 5 節）
│   ├── papers/                # 結構化論文知識頁（Markdown）
│   ├── concepts/              # 跨領域核心概念與實體頁（Markdown）
│   ├── evidence/              # 證據表（每頁一檔，記錄主張與第一手來源之對應，見第七章第 4 節）
│   └── cards/                 # 卡片文字檔（每篇一檔：封面斷行、導語、Card 2–6 與 Card 3 示意圖，見 paper-card-writer）
│
└── web/                       # 【展示層：Web Presentation】供 GitHub Pages 部署之成果
    ├── index.html             # 知識星圖首頁（由 tools/build_home.py 產生，勿手改；含隱藏機關進入「我的星系」#my-constellation）
    ├── assets/                # 前端靜態資源（CSS、JS、字體）
    │   ├── css/
    │   │   ├── theme.css      # 配色體系與全域變數（色碼唯一真實來源）
    │   │   └── starmap.css    # 首頁樣式：星空、左欄懸星索引、知識星圖、群星檔案卡片牆與手機版
    │   └── js/
    │       └── starmap.js     # 首頁互動：星圖與卡片牆篩選、說明框、我的星系與星空背景
    ├── prototypes/            # 樣稿與手機原型（非正式頁面）
    └── papers/                # 每篇論文之專屬雙欄互動頁（由 tools/build_paper_prototype.py 產生，勿手改）
```

---

## 五、三層職責與權限劃分

1. **第一層：Raw Sources (`raw/`)**
   * **性質**：專案的「唯一真實來源（Single Source of Truth）」，**嚴禁 AI 擅自覆寫或刪除**。
   * **來源**：由使用者親自放入的論文文字、筆記草稿，以及專屬個人研究資料夾 `raw/my-focus/`。
   * **AI 權限**：**唯讀（Read-Only）**。嚴禁覆寫、刪除或重新命名其中任何檔案；若發現 `raw/` 檔名年份有誤，一律僅在 `wiki/` 層校正並於日誌提出建議，實際更名須由使用者親自執行。
   * **Git 追蹤狀態（雙倉庫架構）**：`raw/` 已於主倉庫之 `.gitignore` 全目錄排除，故原始素材不隨主倉庫公開。自 2026-11-08 起，`raw/` 改由獨立私有倉庫 [`zhi816/Mine-RAW`](https://github.com/zhi816/Mine-RAW) 版控，在該目錄內自成一個 Git 工作區（並非 submodule，兩倉庫彼此完全獨立）。
   * **雙倉庫操作準則**：在主倉庫執行任何 Git 指令永遠不會觸及 `raw/`。若 `raw/` 內容有變動（使用者放入新文獻，或 AI 經明確指示下載），須另行 `cd raw` 後單獨提交與推送。兩邊無自動連動，完成主倉庫作業後須主動確認 `raw/` 是否也需提交。
   * **殘留代價**：`raw/` 雖已取得版控與離機備份，但因不在主倉庫內，僅 clone 主倉庫的機器仍無法執行 Lint 第 3 條之三層對齊檢查，須同時將 `Mine-RAW` clone 至 `raw/` 才具備完整檢查能力。

2. **第二層：The Wiki (`wiki/`)**
   * **性質**：知識的「編譯結果與累積實體（Compounding Artifacts）」。
   * **特點**：每一篇新來源的加入，不僅是新增一頁，更會自動更新關聯的概念、修正舊論述、建立雙向交叉引用（Cross-References）。
   * **AI 權限**：**完全讀寫與維護（Read & Write）**。
   * **舊路徑轉介**：論文頁、證據表或卡片改名後，可在原路徑保留首行為 `<!-- epoch-kairos:redirect -->` 的 Markdown 轉介檔，連至新檔，以維持追加式日誌中的既有連結。轉介檔不是新的論文、卡片或證據表；建置與檢查腳本以 `tools/wiki_redirects.py` 辨識，且轉介目標仍須存在。

3. **第三層：The Schema (`AGENTS.md`)**
   * **性質**：定義 AI 的作業規範、格式標準與操作工作流（Workflows）。
   * **更新機制**：由使用者與 AI 共同隨需求演進與調整。

4. **展示層：Web Presentation (`web/`)**
   * **性質**：將 `wiki/` 的知識編譯為可在 GitHub Pages 上流暢瀏覽的知識星圖首頁與 3:4 豎版知識圖卡＋深度學術長文。
   * **首頁由資料產生**：`web/index.html` 一律由 `python tools/build_home.py` 讀取 `wiki/papers/`、`wiki/concepts/` 之 Frontmatter 與 `wiki/cards/` 中**已提交**之卡片檔（卡片牆）產生，頁面不手寫任何論文資料；自己尚未提交之卡片檔以 `--card <slug>` 帶入（`paper-card-writer` 之 `references/card-wall.md`）；版面改 `tools/home_template.html`，樣式與互動改 `web/assets/css/starmap.css`、`web/assets/js/starmap.js`，不得直接修改 `web/index.html`。`python tools/build_home.py --check` 可確認現有首頁與資料一致。首頁引用之 `web/assets/` CSS 與 JS 連結帶內容雜湊版本參數（`?v=`），使 GitHub Pages 更新後瀏覽器立即改讀新檔，故修改 `web/assets/` 之 CSS 或 JS 後亦須重建首頁並一併提交。美術方向見 [`DESIGN.md`](./DESIGN.md) 第二至四章。

---

## 六、AI 核心作業流程（Core Operations）

AI 在協作時，必須嚴格遵循以下四大標準作業程序（SOP）：

> **專屬 Skill 一覽**：正本一律置於 `.agents/skills/<名稱>/SKILL.md`，各 AI 於對應工作開始前須先完整讀取。Claude Code 只會自動載入 `.claude/skills/`，故另於該處放置同名轉介檔，內容僅指向正本；修改時只改正本，轉介檔不得另寫規則。
>
> | Skill | 何時使用 |
> |---|---|
> | [`paper-pipeline`](./.agents/skills/paper-pipeline/SKILL.md) | **收錄論文之總入口**：`raw/` 出現新原始檔、使用者要求收錄或上架、或要把某篇補到完成時，先讀此 Skill。依 S0 至 S10 規定每一步照哪份 Skill 做、產出哪些檔案、以哪個指令證明完成（從收件、證據表、論文頁、概念頁與索引、核對、卡片、論文頁網頁，到首頁星圖或我的星系與卡片牆、提交）；附 `pipeline_status.py`（全庫與單篇進度、待收錄原始檔）與 `verify_star.js`（瀏覽器確認星圖或我的星系已上架） |
> | [`wiki-content-audit`](./.agents/skills/wiki-content-audit/SKILL.md) | Ingest 起草前（寫作模式）、Lint 第 2 條與任何事實查核（查核模式）；附 `lint_wiki.py`、`crossref_check.py` 兩支檢查腳本，`issues_for.py`（查某頁之問題與歷史）、`archive_issues.py`（已結案問題歸檔），以及 `references/common-errors.md`（由已結案問題歸納之常見錯誤清單，起草與查核前必讀） |
> | [`academic-paper-translator`](./.agents/skills/academic-paper-translator/SKILL.md) | 將論文譯為繁體中文或重建 PDF 時 |
> | [`paper-pdf-parser`](./.agents/skills/paper-pdf-parser/SKILL.md) | Ingest 第 1 步與查核時，將 `raw/` 論文 PDF 抽成附頁碼標記之文字，以搜尋主張出處；預設用 PyMuPDF，MinerU 僅用於純圖片、亂碼 PDF 或抄寫長公式；輸出一律只當草稿，須回原 PDF 核對，且只可在本機解析 |
> | [`git-sync-guardian`](./.agents/skills/git-sync-guardian/SKILL.md) | 任何 Git 同步、提交與推送（見第十章） |
> | [`paper-card-writer`](./.agents/skills/paper-card-writer/SKILL.md) | Ingest 第 4 步、回填或修訂卡片時：撰寫 `wiki/cards/<slug>.md`（首頁封面卡與論文頁 Card 1–6 之文字、Card 3 示意圖），並建置論文頁、放上首頁卡片牆且兩者皆驗證；`references/` 須逐份讀完，附 `check_cards.py` 檢查腳本、`venue_short_lookup.py` 期刊簡稱查詢腳本與 `verify_page.js`、`verify_wall.js` 瀏覽器驗證腳本 |
> | `subagent-dispatch`（使用者層級，不在本倉庫） | 僅 Claude Code 於使用者的 Mac 上擔任總指揮時使用，正本位於該機之 `~/.claude/skills/subagent-dispatch/`，其他 AI 與其他機器讀不到，亦無須讀取。Claude Code 可能依此把工作派給本機的外部命令列代理（Antigravity Gemini、OpenCode 之 MiniMax、GLM、DeepSeek、Codex 等），並採「子代理交叉驗證數輪，再由總指揮回原文查核、退回修正」之迴圈，故提交、日誌與問題清單之處理紀錄可能出現子代理署名。子代理仍須遵守本檔全部規範（第五章 `raw/` 唯讀、第九章日誌身分標註、第十章只提交自己的修改）；其結論由總指揮核對後才算完成。多個代理同時改檔時，一律依第十章第 8 條各用獨立 worktree |

### 1. Ingest（收錄新來源）
當使用者在 `raw/` 放入新文件或指令收錄一篇論文時，AI 必須依 [`paper-pipeline`](./.agents/skills/paper-pipeline/SKILL.md) 之 S0 至 S10 逐步執行，每一步以其完成條件之指令確認後才進下一步；`python .agents/skills/paper-pipeline/scripts/pipeline_status.py <slug>` 九步皆 OK 才算收錄完成。各步之做法、產出檔案與完成條件以該 Skill 為準；以下 5 步只列不可省略之原則（2026-12-04 起刪去與 Skill 重複之說明）：
1. **讀取來源與核驗**：
   * **事實核驗為前置強制步驟**：凡有 DOI 者，一律先以 Crossref API（`https://api.crossref.org/works/<DOI>`）核對發表年份、作者名單、期刊名稱與卷期頁碼，可執行 `python .agents/skills/wiki-content-audit/scripts/crossref_check.py <slug>`；嚴禁僅憑記憶或原始檔名推定年份。
   * **作者與得獎者必須分離**：`authors` 僅記載該篇論文之實際作者；獎項得獎者另記於 `laureates`，嚴禁混寫（諾貝爾獎常表彰一系列工作，得獎者未必為某單篇之作者）。
   * **證據歸屬必須分離**：須嚴格區分「本篇論文之實驗結果」與「後續他人延伸成果」，後者必須逐筆標註原始出處與年份。
   * **起草前先建證據表**：依 `wiki-content-audit` 寫作模式，將強主張逐條對應至第一手來源之頁碼、表或圖，存為 `wiki/evidence/<slug>.md`（第七章第 4 節）。以原文為準，不得以 `raw/` 中之中文譯本作為證據。
2. **撰寫論文頁**：檔名一律以論文實際發表年份（`paper_year`）為前綴：`wiki/papers/YYYY-<slug>.md`（如 2005 年發表、2026 年獲獎之光遺傳學為 `2005-optogenetics.md`）；獲獎年份以 `award_year`、`honor`、`timeline_year` 標註（第七章第 1 節）。
3. **萃取/關聯概念**：觸及跨領域概念時，同步更新或建立 `wiki/concepts/<concept>.md`，並於論文頁 `concepts` 與概念頁 `papers` 雙向登記（第七章第 2 節）。
4. **編譯網頁成果**：先依 `paper-card-writer` 寫卡片檔（卡片上的數字只能取自證據表，公式只能取自論文頁），再以 `python tools/build_paper_prototype.py <slug>` 產生 `web/papers/<slug>/index.html`、以 `python tools/build_home.py --card <slug>` 重建首頁，兩者皆依該 Skill 驗證；產生後論文頁 `status` 改為 `published`。不得手改 `web/index.html` 與 `web/papers/`。
5. **更新索引與日誌**：群星論文（`my_focus: false`）於 `wiki/index.md` 登記；我的關注論文（`my_focus: true`）改登記於私有倉庫 `raw/my-focus/my-index.md`，不公開列於 `wiki/index.md`。`python .agents/skills/wiki-content-audit/scripts/lint_wiki.py` 之 ERROR 全數排除後，依本章第 5 節寫日誌並提交。

### 2. Query（知識綜合檢索）
當使用者針對知識庫提問時：
1. AI 優先閱讀 `wiki/index.md` 與相關的 `wiki/concepts/`，而非盲目搜尋。
2. 串聯多篇跨學科論文，產出具有明確引用來源（Citations）的深度綜合解答。
3. 若提問產生了具備長期價值的洞見或對比分析，AI 應主動詢問是否將其存入 `wiki/concepts/` 或歸檔為新的知識卡片。

### 3. Lint（知識庫健康檢查）
定期或於使用者要求時執行：
1. **檢查孤島頁面**：標記沒有任何反向連結（Inbound Links）的條目，並比對論文頁 `concepts` 與概念頁 `papers` 兩欄位是否雙向對應。
2. **檢查觀點衝突與技術迭代**：標記被後續新突破推翻或修正的舊論述。
3. **檢查索引一致性**：確保 `raw/`、`wiki/papers/` 與 `web/` 三者的條目與 `status` 標記嚴格對齊（`status: published` 者必須存在對應之 `web/papers/` 目錄）。
4. **檢查符號合規性**：確保全文無任何表情符號（Emoji）。
5. **檢查 LaTeX 公式完整度**：確保公式排版合規，無截斷或解析錯誤；逐項確認化學離子使用 `\mathrm{}` 正體、長公式使用 `aligned` 斷行、公式內不含中文字元、金額已轉義。
6. **檢查年份與作者真實性**：抽查 Frontmatter 之 `paper_year` 與 `authors` 是否與 Crossref 元資料一致，並確認 `authors` 未混入 `laureates`。
7. **檢查標籤合規性**：確認 `domain` 為六大色系之一、`domain_tags` 全數落在第八章白名單內；`my_focus: true` 者須具備 `focus_role`、`focus_direction` 與 `focus_languages`（及選填之 `focus_tags`），並分別取自第七章第 1 節之六類角色鍵值與五大優化方向鍵值。
8. **檢查連結有效性**：確認所有相對路徑連結指向實際存在之檔案，且全庫無 `file:///` 本機絕對路徑與殘留之 `[[...]]` 語法。
9. **檢查核實狀態一致性**：論文頁與概念頁之 `verification` 須與 `wiki/issues.md` 及 `wiki/evidence/` 一致（規則見第七章第 4 節）。
10. **檢查待辦清單格式**：`wiki/todo.md` 之標題、狀態、範圍與必填欄位合規，且編號不重複（規則見第七章第 5 節）。
11. **檢查卡片文字檔**：`wiki/cards/` 各檔之欄位、字數、封面斷行、禁用詞、公式出處、示意圖規格、Card 3 方法出處（2026-11-27 起）、Card 4 數字與證據表（新卡片依位置比對）、Card 5 出處（新卡片須對到後續研究列與獎項官方來源），均符合 `paper-card-writer`。
12. **檢查紀錄完整性**：日誌與問題清單只能追加，曾提交過之日誌條目與問題編號現在都須還在（比對 Git 歷史，見第十章第 9 條）；問題與待辦之「關聯」所列編號須存在（見第七章第 4、5 節）。

> **工具分工**：第 1、3、4、5、7、8、9、10、12 條之可機械判斷部分由 `python .agents/skills/wiki-content-audit/scripts/lint_wiki.py` 執行（公式、化學式與長公式為啟發式檢查，警告須人工判斷）；第 6 條由 `crossref_check.py` 執行（需網路）；第 11 條由 `python .agents/skills/paper-card-writer/scripts/check_cards.py` 執行（`--missing` 另列出尚無卡片檔之論文）；第 2 條與內容事實查核依 `wiki-content-audit` 查核模式人工進行，發現之問題一律登記於 `wiki/issues.md`，不得只寫在日誌。每篇論文從原始檔到上架首頁之各步驟是否完成，以 `python .agents/skills/paper-pipeline/scripts/pipeline_status.py` 檢查（`--new` 列出 `raw/` 中尚未收錄之原始檔）。

### 4. Handoff（接手與交接）
多個 AI 輪流接手同一專案。交接脈絡一律從下列來源取得，不從日誌整份讀取：
1. **接手順序**：
   1. `git log --oneline -10`：最近完成的工作。每筆日誌條目皆對應一個已推送之提交（第十章第 6 條），提交清單即日誌之精簡目錄。
   2. 整份閱讀 `wiki/todo.md`：尚未完成之工作與等待使用者確認之事項。本檔完成即刪，篇幅維持精簡，可整份讀取。
   3. 視任務需要，閱讀 `wiki/issues.md` 之 `open` 條目與 `DESIGN.md` 第八章待決事項；查特定頁面之問題與歷史，以 `python .agents/skills/wiki-content-audit/scripts/issues_for.py <slug>` 取得。
   4. 仍需日誌細節時，執行 `python .agents/skills/git-sync-guardian/scripts/log_tail.py`：預設輸出最後 3 筆，`-n` 調整筆數，`--grep <關鍵字>` 查特定事項。
2. **日誌只寫不讀**：不得整份讀取 `wiki/log.md`。日誌為歷史紀錄，其中已被取代之規則與決策不得視為現行指示；現行規範一律以 `AGENTS.md`、`DESIGN.md` 為準。查特定事項以 `log_tail.py --grep` 或搜尋工具取得相關條目。
3. **交接寫入待辦，不寫入日誌**：工作做到一半、需要他人接手，或須等使用者確認才能動工時，登記於 `wiki/todo.md`（格式見第七章第 5 節），不得以日誌條目充當交接清單。完成時刪除該條目，並於當次日誌條目寫明編號（例如「完成 TD-003」）。
4. **讀檔編碼**：全庫文字檔一律為 UTF-8（無 BOM）。Windows PowerShell 5.1 之 `Get-Content` 預設以系統碼頁讀檔，須加 `-Encoding UTF8`，否則中文顯示為亂碼；以行數截尾（`tail -n`、`Get-Content -Tail`）亦會切在條目中間，讀日誌一律改用 `log_tail.py`。

### 5. 日誌格式（`wiki/log.md`）
日誌記錄已完成之工作，只追加、只寫不讀（本章第 4 節）。2026-12-04 自原 Ingest 第 5 步獨立成節，任何工作寫日誌皆依本節：
* 在 `wiki/log.md` 結尾追加一筆紀錄，**第一條與第二條必須明確寫清 AI 身分名稱與底層模型版本型號**：
  ```markdown
  ## [YYYY-MM-DD HH:MM] <動作> | <標題> | <領域標籤>
  - **執行代理**：<AI 名稱與所屬機構>（例如：Claude Code by Anthropic）
  - **模型版本**：<底層 LLM 型號與版本>（例如：Claude Opus 5）
  - **具體變更**：<簡述操作要點與產出檔案>
  ```
* **標題第三段（`<領域標籤>`）**：操作對象為單一論文或概念頁時，填其 `domain_tags`（須取自第八章白名單，以空格分隔）；涉及多個條目或全庫之操作（如 `init`、`config`、`rule`、`audit`、`lint`、`git`）一律填 `全域`，不得改用 `多領域` 等其他寫法。本規則於 2026-11-08 合併入 main 後生效；此前之條目（含於其他分支並行寫入者）缺漏第三段、使用 `多領域` 或白名單外標籤者維持原樣，不回溯修改，以維持日誌 append-only 之完整性。
* **動作類型（`<動作>`）一律取自下列詞彙**，不得自創：
  `init`（初始化）、`ingest`（收錄新來源）、`query`（綜述檢索）、`lint`（健康檢查）、`audit`（規範審查）、`fix`（錯誤修正）、`rule`（規範變更）、`design`（視覺設計）、`math`（公式修訂）、`update`（內容更新）、`config`（組態變更）、`git`（版本控管）。
* **標題時間一律以指令取得，嚴禁憑估計或記憶填寫**：寫入標題前先執行 `python .agents/skills/git-sync-guardian/scripts/log_time.py`，將輸出之臺北時間（UTC+8，格式 `YYYY-MM-DD HH:MM`）原樣填入 `## [...]`。此腳本不受本機時區影響，Windows、macOS 與雲端環境皆適用。`stage_log.py` 會擋下晚於現在 5 分鐘以上、或早於現在 60 分鐘以上之自己的新條目（後者僅於推送失敗後重試等情形，可以 `--allow-stale-log` 放行）。
* **日誌連結一律使用相對路徑**，嚴禁寫入 `file:///C:/...` 等本機絕對路徑，以確保在 GitHub 與他台機器上皆不失效。
* **寫入日誌即提交**：日誌條目代表一項工作已完成。追加自己的條目後，須在同一回合內依第十章以 `safe_commit_push.sh` 提交並推送該條目與本項工作修改的檔案，無須等待使用者另行指示（使用者明確要求暫緩時除外）。工作尚未完成、或使用者要求先不提交時，先不寫日誌；需記下進度或交接者，登記於 `wiki/todo.md`（見本章第 4 節）。寫入一律追加於檔尾，不得讀取後整檔覆寫，亦不得改動他人條目。

---

## 七、內容與格式規範

### 1. Wiki 論文頁標準 Frontmatter 規範 (`wiki/papers/`)
每篇 Markdown 檔案頭部必須包含 YAML 元資料。針對諾貝爾獎等重大獎項與論文發表存在時間差之情況，一律採取**「雙年份標註規則（Dual-Year Rule）」**，且嚴禁包含任何 Emoji：

```yaml
---
title: "論文完整英文標題"
title_zh: "中文通俗譯名"
paper_year: 2005              # 原始論文發表年份（須經 Crossref 核驗之真實學術發表時間）
award_year: 2026              # 榮譽表彰或獲獎年份（如諾貝爾獎頒發年，無則填同 paper_year）
timeline_year: 2026           # 時間線歸檔節點（預設依重大影響/獲獎年 award_year 排序）
authors: "該篇論文之實際作者名單（依期刊署名順序）"
laureates: "獎項得獎者名單（若與作者不同；無獎項則省略此欄）"
venue: "Nature Neuroscience, 8(9), 1263-1268"   # 僅記期刊與卷期，不混入獎項
venue_short: "PNAS"           # 選填：期刊或會議簡稱，供論文頁資訊欄與首頁顯示；僅限通用縮寫或 Crossref short-container-title（規則見下方說明）
honor: "2026 諾貝爾生理學或醫學獎（表彰事由）"      # 不加顯示層前綴，呈現樣式由前端決定
domain: "bio"                 # 單選，對應 theme.css 六大色系：bio / ai / physics / econ / chem / human
domain_tags: ["#神經科學", "#生物科技"]            # 多選，須取自第八章標籤白名單
concepts: ["neural-circuits"] # 關聯之 wiki/concepts/ 頁，供 Lint 檢查反向連結
status: "wiki"                # planned（僅立案）/ wiki（已有 Wiki 頁）/ published（已產出網頁）
verification: "unverified"    # 內容核實狀態：unverified / partial / issues / verified（見第七章第 4 節）
hook: "一句話摘要本篇做了什麼與為何重要"   # 網站不顯示，只作為撰寫卡片檔「導語」之素材；仍不得擴大研究結論
card_line: "用一道藍光，開關大腦裡特定的神經元"     # 首頁卡片星窗內之短句，20 字以內（規則見下方說明）
key_papers:                   # 獎項表彰多篇工作時，逐筆列出奠基論文與 DOI
  - "Nagel et al. (2003) ... PNAS 100:13940-13945. https://doi.org/10.1073/pnas.1936192100"
my_focus: false               # 若為使用者特別關注則標記為 true
doi_url: "https://doi.org/10.1038/nn1525"
---
```

> **雙年份呈現原則**：
> 在前台首頁（知識星圖之說明框）與每篇論文的封面卡片上，必須同時清晰並列標記 **「2005 發表 ｜ 2026 諾貝爾獎」**（以光遺傳學為例），兼顧科學史發表真實性與當代獲獎影響力。首頁一律簡稱「諾貝爾獎」；論文頁（Card 1 底部與長文頂部）寫 `honor` 括號前之獎項全名，如「2005 發表 ｜ 2026 諾貝爾生理學或醫學獎」（2026-11-09 使用者確認，依樣稿「論文頁 F」）。

> **期刊簡稱（`venue_short`，選填）**：
> 論文頁資訊欄與首頁顯示期刊或會議簡稱；未填時由 `venue` 自動縮短（取括號內縮寫或第一個逗號前之全名）。自動結果在論文頁資訊欄超過兩行（建置自我檢查會提示）或首頁卡片牆雙年份被截斷時（`verify_wall.js` 會提示），依序填期刊或學會自己通用的縮寫（`PNAS`、`AER`、`PRL`）或 Crossref 之 `short-container-title`；兩者皆無則不填；學會縮寫查不到第一手出處者，須經使用者確認才可填。不得自創縮寫或以中文意譯。修改後須重建首頁（`python tools/build_home.py`）。細則見 `paper-card-writer` 之 `references/paper-page.md` 第三節。

> **單篇頁容納多篇工作之原則**：
> 諾貝爾獎常表彰橫跨數年的一系列論文。此時以最具代表性之單篇為主軸建立頁面，其餘奠基論文一律列入 `key_papers`，並於頁首加註本頁範圍說明，嚴禁將多篇成果混記為單篇之貢獻。

> **卡片一句話（`card_line`，論文頁必填）**：
> 首頁卡片牆採 F 版型「星窗＋一句話」（見 [`DESIGN.md`](./DESIGN.md) 第二章第 3 節），星窗內以學科色顯示 `card_line`，分行位置寫在卡片檔之「封面斷行」。論文頁 Card 1 用卡片檔中 60 字以內之「導語」（`hook` 多半過長且多術語，2026-11-09 起）；論文頁長文開頭用論文頁內文標題下之開頭引言（`> 「……」`）。`hook` 不在網站任何位置顯示，只作為撰寫導語之素材（2026-11-09 使用者確認），故不刪除，仍為必填且須忠於原文。`card_line`、導語、`hook` 三者不得互相代用。補充細則、斷行規則與範例見 `paper-card-writer` 之 `references/cover.md`，不得與下列規則衝突。撰寫規則：
> * 20 字以內，全形標點計入字數。
> * 主詞是「這篇做了什麼」，寫出具體的動作與對象，讓非本領域讀者一眼看懂。
> * 不用「開創性」、「顛覆性」、「革命性」等評價形容詞，不用縮寫與術語（如 NMT、RAG、Transformer）；研究對象之語言名、物質名可保留。
> * 不放數值與公式；「第一次」、「證明」等強斷言須有論文頁正文或 `wiki/evidence/` 證據表支持。
> * 須能切成封面斷行：全形逗號必在行尾、每行 9 字以內、最多 3 行（`paper-card-writer` 之 `references/cover.md` 第三節）；`lint_wiki.py` 會估算最少行數並提示。
> * 範例：光遺傳學「用一道藍光，開關大腦裡特定的神經元」、Attention「不再逐字讀句子，讓每個字同時看見整句」、LIGO「第一次直接測到黑洞相撞發出的重力波」、Aghion「新技術淘汰舊技術，經濟才能長期成長」、賽德克語機器翻譯「讓電腦在賽德克語與中文之間翻譯」。

> **個人關注欄位（僅 `my_focus: true` 者填寫）**：
> 前台「我的星系」以下列欄位分類與呈現使用者之研究關注，置於 `my_focus` 之後：
> ```yaml
> my_focus: true
> focus_role: "senior-thesis"              # 單選主分類，對應 raw/my-focus/ 資料夾，取下表六值之一
> focus_tags: []                           # 選填多選，兼屬之其他類別（取同六值，不得與 focus_role 重複）
> focus_direction: "morphology"            # 單選必填，決定「我的星系」環狀分團，取下表五值之一
> focus_languages: ["泰雅語", "太魯閣語"]   # 研究對象之低資源語言
> ```
> * **`focus_role`** 依 `raw/my-focus/` 之實體資料夾分類，僅能取下列六值之一：
>
>   | 鍵值 | 名稱 | 對應 `raw/my-focus/` 來源 |
>   |---|---|---|
>   | `senior-thesis` | 學長姐論文 | `學長姐論文/` |
>   | `report` | 報告題材 | `報告論文題材/` |
>   | `taiwan-research` | 國內研究 | `台灣相關論文/`（臺灣大專院校與研究機構之語言學、南島語評測等研究） |
>   | `international` | 國際文獻 | `英文論文/` |
>   | `llm-assisted` | 大模型LLM | `大模型輔助/`（凡核心為 LLM／RAG／Agentic AI 技術架構者技術優先歸此） |
>   | `daily-picks` | 每日推介 | `每日推介/`（排程自動推薦下載區） |
>
> * **`focus_tags`**（選填）列出同時符合之其他角色類別（取上表同六個鍵值，不得與 `focus_role` 重複）；沒有兼屬者省略或填 `[]`。首頁篩選鍵會同時命中 `focus_role` 與 `focus_tags`，首頁說明框與論文頁資訊欄並列顯示全部類別，卡片封面右上角只顯示主分類 `focus_role`。
>
> * **`focus_direction`** 依論文主要之翻譯優化或研究方向決定「我的星系」環狀分團位置，僅能取下列五值之一：
>
>   | 鍵值 | 名稱 | 涵蓋方向 |
>   |---|---|---|
>   | `morphology` | 構詞與分詞 | 構詞解析、詞綴特徵、重斷詞與分詞切分設計 |
>   | `data-corpus` | 資料與語料 | 資料增強、雙語詞典擴充、平行語料庫與課程／持續預訓練 |
>   | `transfer-align` | 遷移與對齊 | 親屬語言遷移、多語言翻譯與跨語言表徵對齊 |
>   | `llm-rag` | 大模型與檢索 | 大模型提示推理、檢索增強生成、後編輯與知識管理代理 |
>   | `linguistics-eval` | 語言與評測 | 南島語語言學本體、方言計量、評測基準與領域綜述 |
>
> * **`focus_languages`** 列出研究所針對之低資源語言，以中文語言名稱書寫（如 `賽德克語`、`北薩米語`），不列中文、英文、義大利語、俄語等高資源對照或樞紐語言。涵蓋同一語族五種以上語言之綜合研究，以語族名稱代之（臺灣南島語一律寫作 `臺灣南島諸語`）。綜述或非以特定語言為研究對象者填空陣列 `[]`。

### 2. Wiki 概念頁標準 Frontmatter 規範 (`wiki/concepts/`)
概念頁檔名一律為英文小寫連字號之 slug：`wiki/concepts/<concept>.md`，該 slug 即論文頁 `concepts` 欄位所引用之鍵值。每篇概念頁頭部必須包含以下 YAML 元資料，且嚴禁包含任何 Emoji：

```yaml
---
title: "Neural Circuits & Causal Deconstruction"   # 概念英文名稱
title_zh: "神經迴路因果解耦"                         # 中文名稱
domain: "bio"                 # 單選，取概念之主要學科，決定前台配色
domain_tags: ["#神經科學", "#生物科技"]            # 多選，須取自第八章標籤白名單
papers: ["2005-optogenetics"] # 引用本概念之 wiki/papers/ 檔名（不含 .md）
related_concepts: []          # 相關之其他概念頁 slug，僅可列出已存在之頁面
verification: "unverified"    # 內容核實狀態，同論文頁（見第七章第 4 節）
---
```

> **雙向對應原則**：論文頁 `concepts` 列出某概念 slug 時，該概念頁之 `papers` 必須反向列出該論文，反之亦然。任一端新增、刪除或更名時，須同步更新另一端。

### 3. 論文頁版面與六張卡 (`web/papers/`)
每篇論文之網頁採自適應版面：桌面為雙欄，左側 3:4 卡片可以箭頭、圓點或方向鍵左右切換並保持固定，右側為 KaTeX 學術長文，可獨立上下捲動；手機為上下疊放，最上方為長文頁首，其下為可左右滑動之卡片與對應段落，並附「隨卡片｜全文」開關。版面細節以 [`DESIGN.md`](./DESIGN.md) 第五章為準（2026-12-04 起原桌面與手機佈局說明移至該處）。

#### 3:4 豎版知識圖卡之 6 張節奏規範：
> 各卡之欄位、字數上限、內容來源與 Card 3 示意圖規格，以 `paper-card-writer` 為準；卡片文字存於 `wiki/cards/<slug>.md`。

* **Card 1｜時代銘文（The Hook）**：標題、雙年份、領域標籤與一句白話導語。
* **Card 2｜世紀瓶頸（The Dilemma）**：過去的做法與為何卡關。
* **Card 3｜突破架構與原理（The Secret）**：核心原理，以 KaTeX 呈現原文公式並附示意圖。原文只有通用評估指標公式、只有資料處理公式或完全沒有公式時，不得自編公式，改用無公式模式（2026-11-09、11-10 使用者確認；`references/card-03-secret.md` 第四節）。
* **Card 4｜決定性數據（The Evidence）**：決定性實驗的大數字指標，數字只取自證據表。
* **Card 5｜時代典範轉移（The Revolution）**：後續之產業、臨床或學術典範轉移。發表兩年內、尚無後續研究者改用新論文模式，寫本篇公開之資源與作者列出之限制、下一步，不得編造影響（2026-11-09 使用者確認；`references/card-05-revolution.md` 第六節）。
* **Card 6｜跨界思維與啟發（The Kairos）**：跨領域反思與結尾金句。

> **我的關注論文改用新六章**（`my_focus: true`；2026-11-20 使用者決定，由來見 `HISTORY.md`）：我的關注論文之卡片與論文頁長文改為：**01 一句話看懂**（封面加速覽：語言、任務、方法、資料、是否公開）、**02 要解決的問題**、**03 方法流程**（輸入、步驟、輸出）、**04 資料與實驗**、**05 結果**（基準與本篇對照）、**06 限制與可用性**（限制、要留意、公開程度、適合報告；長文末另有「延伸想法」小節）。不放開頭引言與示意圖；原文有核心公式時可放於 03。寫法見 `paper-card-writer` 之 `references/focus/`，論文頁骨架見 `paper-pipeline` 之 `references/paper-page-template.md`。群星論文維持上列六張，是否全站跟進日後再定。

### 4. 內容核實：核實狀態、問題清單與證據表
內容核實以下列三者記錄，`lint_wiki.py` 會檢查三者一致（由來見 [`HISTORY.md`](./HISTORY.md) 2026-11-09）：

1. **`verification` 欄位（論文頁與概念頁必填）**：

   | 值 | 意義 | 條件 |
   |---|---|---|
   | `unverified` | 尚未依 `wiki-content-audit` 查核 | 無 |
   | `partial` | 部分卡片或主張已查核，目前無未結問題 | `wiki/issues.md` 中本頁無 `open` 問題 |
   | `issues` | 已查出問題且尚未全部修正 | `wiki/issues.md` 中本頁至少一筆 `open` 問題 |
   | `verified` | Card 1–6 與正文之強主張已逐項對應來源 | 本頁無 `open` 問題，且 `wiki/evidence/<slug>.md` 存在 |

   新收錄之頁面，若已依寫作模式完成證據表並逐項核對，可直接標 `verified`；否則標 `unverified`。

2. **問題清單 `wiki/issues.md`**：查核模式之每項發現登記一筆，格式如下，編號流水不重用（新編號以 `python .agents/skills/git-sync-guardian/scripts/stage_issues.py --next-id` 取得，同時掃描歸檔與日誌）。本檔只放尚未結案之條目，不分節，條目依登記先後排列：
   ```markdown
   ### EK-001 | open | papers/1982-hopfield-network.md | Card 3 | 過度表述
   - **問題**：頁面寫法與原文差異（引用原句或行號）。
   - **來源**：第一手來源連結與頁／節／表／圖。
   - **發現於**：wiki/log.md [YYYY-MM-DD HH:MM] audit（執行代理）
   ```
   * 第二段狀態取 `open`（待修正）、`fixed`（已修正）、`wontfix`（經使用者同意保留，須加註理由）。第三段為相對於 `wiki/` 之檔案路徑；第五段判定取 `wiki-content-audit` 之六種判定。
   * 修正時將狀態改為 `fixed`，並追加一行 `- **處理**：日期、執行代理、修正方式`。問題清單非日誌，可就地更新狀態，但不得刪除條目。條目可用之欄位為 `問題`、`來源`、`發現於`（以上必填）、`處理`（已結案者必填）、`複核`、`重開`、`總核`、`關聯`、`前身`（誤刪而編號已被他筆使用之原條目，見第十章第 9 條）。`關聯` 列出相關之問題或待辦編號（如 `- **關聯**：EK-090、TD-007`），`lint_wiki.py` 檢查所列編號確實存在。
   * **寫明誰發現、誰修正**（2026-11-27 經使用者同意）：「發現於」與每一行「處理」「複核」「總核」都要寫出代理名稱與模型，如 `Codex by OpenAI（GPT-6）`；使用者發現者寫「使用者」。子代理找到的問題，「發現於」寫「<子代理>（模型）提出，<總指揮>（模型）核對」，不得只寫登記者；「處理」寫實際動手修正者。只寫日誌時間（如 `wiki/log.md [YYYY-MM-DD HH:MM] audit`）不夠。`lint_wiki.py` 對 EK-234 以後之條目檢查；EK-233 以前之條目不回補，發現者可由所引日誌條目之「執行代理」查得。
   * **須等使用者才能修的問題**：修正須等使用者決定、補檔或同意時，問題維持 `open`，另於 `wiki/todo.md` 開一筆 `waiting` 待辦寫明等待事項，兩邊以 `關聯` 互指；待辦解決並刪除後再修正問題，修好後結案。問題仍為 `open` 而關聯之待辦已刪除時，`lint_wiki.py` 提醒可以動手修正。
   * **歸檔（2026-11-22 使用者同意）**：已結案（`fixed` / `wontfix`）之條目搬到 `wiki/issues/closed/<相對於 wiki/ 之檔案>`，一頁一檔（例如 `wiki/issues/closed/papers/1982-hopfield-network.md`），內容原封不動，僅相對連結換算為歸檔檔位置；`wiki/issues.md` 因此平常幾乎是空的。規則如下：
     - 結案當下只改狀態、補「處理」行，條目留在 `wiki/issues.md`，不得自行剪貼搬移。多個代理共用工作目錄，有人剪走條目而未提交時，他人提交問題清單會被 `stage_issues.py` 擋下。
     - 搬移一律以 `python .agents/skills/wiki-content-audit/scripts/archive_issues.py --apply --agent "<代理名稱>"` 一次完成：本機須與遠端一致，`wiki/issues.md` 與 `wiki/issues/` 須無任何未提交修改（否則拒絕執行），只搬 HEAD 版已結案者，寫檔後立即提交推送，提交不寫日誌。由總指揮或使用者指定之代理於一批工作完成後執行；`lint_wiki.py` 於已結案未歸檔條目達 10 筆時提醒；平行 worktree 中不得執行。
     - 歸檔只追加，已歸檔條目不再修改（唯一例外：所連檔案改名致連結失效時，可更新連結路徑），歸檔檔不得含 `open`。同一處再出問題時另開新編號，並加一行 `- **關聯**：EK-NNN` 指向舊條目。
     - 查核、修正或撰寫卡片前，以 `issues_for.py <slug>` 讀本頁未結問題與已歸檔之舊紀錄，不讀整份問題清單。頁面改名時保留轉介檔，歸檔檔留在舊路徑，`issues_for.py` 順著轉介檔一併列出。
   * 頁面最後一筆 `open` 問題修正後，同步將 `verification` 改為 `partial`（或於證據表完成後改為 `verified`）。

3. **證據表 `wiki/evidence/<slug>.md`**：每頁一檔，slug 與論文頁或概念頁檔名相同，格式如下：
   ```markdown
   # 證據表：<slug>
   - **採用版本**：正式版／預印本／勘誤，並附連結
   - **查核者**：執行代理與模型版本，日期

   | 位置 | 主張 | 類型 | 第一手來源與精確位置 | 判定 |
   |---|---|---|---|---|
   | Card 4 | 容量約 0.15N | 本篇研究結果 | Hopfield 1982, p. 2556 | 符合來源 |
   ```
   * 「類型」取 `wiki-content-audit` 之五類：本篇研究結果、後續研究、作者解釋、依原文數據計算、Wiki 詮釋。
   * 證據表只收強主張（數值、公式、「首次／證明／導致」等斷言、後續成果歸屬、臨床或監管狀態），敘事性背景句無須逐句列入。
   * 數值須逐一寫出並附表列與欄位，不得只寫「表 N 各數值」；論文頁每一條區塊公式須登記原文式號或頁碼，原文沒有的公式不得以區塊公式呈現（細則見 `wiki-content-audit` 寫作模式第 2、3 步）。`verified` 只代表當時已逐項核對，之後撰寫卡片者仍須回原文抽查（`paper-card-writer` 第二節第 17 條）。
   * **方法步驟逐步登記**（2026-11-27 經使用者同意）：Card 3（我的關注論文為 03）之每個方法步驟一列，「位置」寫 `方法-N`，「主張」附 `〔原文：…〕` 照抄原文用詞；作者列為未來工作者另列「未來工作」並附 `〔關鍵詞：…〕`。卡片步驟行尾以 `〔方法-N〕` 指到該列，由 `check_cards.py` 比對名詞，並經他模型方法定向審查（`paper-card-writer` 之 `references/file-format.md` 第八節）。
   * **「位置」寫齊、後續研究與獎項附出處**（2026-11-27 經使用者同意）：一列被哪幾張卡用到，「位置」就寫哪幾張；Card 5 每筆後續研究附 DOI；獎項登記官方來源（得獎者不一定是本篇作者）。新卡片之強斷言、Card 4 數字與 Card 5 里程碑只與位置對應本卡之列比對（`paper-card-writer` 之 `references/file-format.md` 第九節）。

### 5. 待辦清單 `wiki/todo.md`
登記尚未完成之工作：交接事項、做到一半的任務、須等使用者確認才能動工的工作。各檔分工如下，不得混記：

| 檔案 | 記錄對象 |
|---|---|
| `wiki/log.md` | 已完成之工作（歷史，只追加） |
| `wiki/issues.md` | Wiki 內容與第一手來源不符之處（查核發現） |
| `DESIGN.md` 第八章 | 美術方向之選擇題本身（選項、建議與否決理由） |
| `wiki/todo.md` | 其餘尚未完成之工作；美術待決定案後之實作工作亦登記於此 |

1. **條目格式**：不分節，條目依編號排列，格式如下：
   ```markdown
   ### TD-001 | open | web | 一句話說明要做什麼
   - **內容**：要做什麼、涉及哪些檔案、怎麼做。
   - **完成條件**：做到什麼程度算完成。
   - **等待**：須等使用者決定之事項（狀態為 waiting 時必填）。
   - **負責**：執行代理（狀態為 doing 時必填）。
   - **進度**：已完成與卡住之處（選填，做到一半時填寫）。
   - **關聯**：相關之問題或待辦編號，如 EK-090（選填）。
   - **來源**：wiki/log.md [YYYY-MM-DD HH:MM] 或使用者指示；登記日期與執行代理。
   ```
   待辦與某頁之問題有關時，以「關聯」寫出問題編號，不只在內文順帶提及；`lint_wiki.py` 檢查編號存在，`issues_for.py <slug>` 查某頁時一併列出提到本頁或關聯到本頁問題之待辦。
2. **狀態**：`open`（可直接接手）、`waiting`（等使用者決定，不得自行動工）、`doing`（某代理進行中，他人不得重複接手；中斷時改回 `open` 並寫明進度）。完成或放棄（放棄須經使用者同意）時直接刪除條目，不設完成狀態，歷史由日誌與 Git 保存。
3. **範圍**：`wiki`（`wiki/` 內容）、`web`（展示層）、`raw`（原始資料，實際操作仍受第五章限制）、`rule`（`AGENTS.md`、`DESIGN.md`、`README.md` 等規範文件）、`skill`（`.agents/skills/` 與其腳本）。
4. **編號**：`TD-` 加三位數流水號，不重用。新增前執行 `python .agents/skills/git-sync-guardian/scripts/stage_todo.py --next-id` 取得下一號（取本檔與日誌中出現過之最大編號加一，故刪除條目時當次日誌須寫明編號）。
5. **更新與提交**：本檔非日誌，狀態、進度與內容可就地修改，完成即刪；提交時只暫存自己這次新增、修改或刪除之條目，以 `safe_commit_push.sh --todo TD-NNN` 逐條暫存（第十章第 5 條）。
6. **不必寫日誌的情形**：只新增或更新待辦條目、而無其他已完成工作時，可直接提交，不另寫日誌。

---

## 八、專業領域標籤（Domain Tags）標準

標籤採**兩層制**，以兼顧色彩一致性與檢索彈性：

1. **`domain`（單選，必填）**：決定該條目在前台的配色，僅能取 `bio`、`ai`、`physics`、`econ`、`chem`、`human` 六值之一（見第二章對應表與學科邊界說明）。
2. **`domain_tags`（多選，必填）**：供知識星圖連線與篩選之細分標籤，一律取自下方白名單。

### 標籤白名單與色系歸屬

| 所屬 `domain` | 可用標籤 |
|---|---|
| `ai` | `#人工智慧`、`#深度學習`、`#強化學習`、`#計算機視覺`、`#計算生物`、`#自然語言處理`、`#計算語言學`、`#數學` |
| `bio` | `#生物科技`、`#結構生物學`、`#基因工程`、`#分子生物`、`#免疫學`、`#神經科學`、`#農業科技`、`#古人類學` |
| `physics` | `#天體物理`、`#量子物理`、`#宇宙學`、`#統計物理`、`#地球科學`、`#氣候科學` |
| `econ` | `#制度經濟學`、`#宏觀經濟學` |
| `chem` | `#材料科學`、`#清潔能源`、`#化學合成` |
| `human` | `#語言學`、`#心理學`、`#社會學` |

> **白名單維護規則**：
> 若新收錄之論文確實無任何既有標籤可用，不得逕自新增。須先在本章表格中正式登記新標籤並指定其所屬 `domain`，再於論文頁使用，且須於 `wiki/log.md` 留下一筆 `rule` 紀錄。此舉確保前台篩選器與配色永不出現無主標籤。
>
> **已收斂之舊標籤**：早期條目曾使用 `#腦科學`、`#有機化學`、`#臨床醫學`、`#AI-for-Science`、`#代謝醫學`、`#量子計算`、`#腫瘤生物學`、`#創新經濟學`、`#精準醫療`、`#世界模型`、`#氣候韌性` 等白名單外標籤，已於 2026-11-06 索引重建時收斂至上表；概念頁曾使用之 `#計算神經學`、`#腦機介面` 亦於 2026-11-07 收斂。上列標籤後續收錄不得再使用。
>
> **白名單調整紀錄**：2026-11-07 與 2026-11-08 之標籤登記、改歸與學科重劃（經使用者確認）之經過見 [`HISTORY.md`](./HISTORY.md)。上限原則：`domain` 以不超過七值為度，以維持色彩可辨識度，細分需求一律交由 `domain_tags` 承擔。

---

## 九、使用者原則最高條款
* **尊重使用者的審核權限**：未經使用者明確指示或確認，不可擅自批量竄改核心檔案。
* **日誌身分與模型型號硬性標註**：每次寫入 `wiki/log.md` 時，必須在條目中如實載明當前操作之「AI 代理身分名稱」（例如：Antigravity by Google DeepMind）與「底層模型版本型號」（例如：Gemini 3.8 Flash），嚴禁匿名或省略，以確保知識庫長期演進之審計透明度。
* **保持專案輕量**：主倉庫一律不收納原始 PDF 大檔案，原始 PDF 僅存於私有倉庫 Mine-RAW（見第五章）；`wiki/` 與 `web/` 引用原文時一律採用 DOI/arXiv 官方超連結跳轉。
* 另有三項全庫原則分見他章：禁用表情符號（文件開頭與入口速查）、提交必含推送（第十章第 1 條）、LaTeX 完美適配與不得自編公式（第三章、第七章第 3 節）。

---

## 十、多 AI 協同開發與雙倉庫版本控制協定（Multi-AI Git Protocol）

> 多個 AI（Anthropic Claude Code、OpenAI Codex、Google Antigravity 等）在不同環境非同步提交，且專案有公開主倉庫（`Epoch-Kairos`）與私有倉庫（`Mine-RAW`，位於 `raw/`）兩個倉庫，全體代理須遵守以下各條。第 1 至 7 條之細則、指令與 SOP 以 [`git-sync-guardian`](./.agents/skills/git-sync-guardian/SKILL.md) 為準（2026-12-04 起本章只留摘要）；各條之由來見 [`HISTORY.md`](./HISTORY.md)。

1. **提交必含推送（Commit Implies Push）**：`commit` 與 `push` 為單一原子操作，嚴禁將 commit 留在本機；回報完成時本機須與遠端對齊（`Ahead: 0`）。
2. **動工前先檢查遠端（Pre-flight Fetch Check）**：實質修改或 `git pull` 前先執行 `git fetch origin main`；遠端領先則快進或合流，分岔則三方合併並保留各方日誌，不得強制推送。
3. **雙倉庫一體化（Dual-Repo Parity）**：開工前兩個倉庫皆須確認已與遠端同步；涉及 `raw/` 之修改另在 `Mine-RAW` 提交推送，不可顧此失彼。
4. **日誌並行合流（Log Append-Only Concurrency）**：`wiki/log.md` 合併衝突時依時間戳記排序並保留全部條目（`merge_log.py`），嚴禁覆蓋他人紀錄。
5. **只提交自己的修改（Commit Only Your Own Changes）**：嚴禁 `git add -A`、`git add .`、`git commit -a`；提交前以 `git diff --stat` 逐檔確認，只暫存自己修改的檔案。`wiki/log.md` 只提交自己的條目（`stage_log.py`）；`wiki/issues.md` 以 `--issue EK-NNN` 逐條暫存（歸檔搬移只能由 `archive_issues.py` 執行，提交時以 `--issue ARCHIVED`）；`wiki/todo.md` 以 `--todo TD-NNN` 逐條暫存。合流以 `git merge --autostash` 保留他人未提交之修改，不得併入自己的提交。
6. **寫入日誌即提交（Log Implies Commit）**：追加自己的日誌條目後，須在同一回合內提交並推送；細則見第六章第 5 節。
7. **工具鏈**：版控一律以 `git-sync-guardian` 之腳本操作（`status`、`sync`、`safe_commit_push` 皆有 Python 與 Bash 版，Windows PowerShell 或沙盒環境優先用 `.py`）。`safe_commit_push` 須明確列出倉庫內單一相對檔案路徑並以 `--agent` 指定執行代理，只在 `main` 且 fetch 成功後才暫存與提交。

8. **「平行 worktree 作業（Parallel Worktrees）」**（2026-11-15 經使用者同意）：
   - 總指揮（目前為使用者 Mac 上之 Claude Code，依 `subagent-dispatch`）可讓多個會改檔的代理同時工作，例如同時收錄數篇論文。每個代理各用一個由該 Skill 之 `worktree.sh create` 建立之獨立 worktree（detached，不開分支），不在主倉庫工作目錄內改檔。`raw/` 與 `.venv-mineru` 以符號連結指向主倉庫那份，`raw/` 仍依第五章唯讀。
   - **動工前劃分檔案歸屬**，寫入任務書：每個代理只能改自己那篇之 `wiki/papers/<slug>.md`、`wiki/evidence/<slug>.md`、`wiki/cards/<slug>.md`、`web/papers/<slug>/`，以及任務書指名之新概念頁。其餘皆為共用檔案，由總指揮負責：`wiki/log.md`、`wiki/issues.md`（含 `wiki/issues/closed/`）、`wiki/todo.md`、`wiki/index.md`、既有概念頁、`web/index.html`、他篇論文頁（含因卡片編號後移而需重建者）、`raw/my-focus/my-index.md`。代理為了驗證而在 worktree 中重建首頁等共用檔案無妨，但這些改動不收回。
   - **worktree 內不提交、不推送、不寫日誌**；`safe_commit_push` 只能在 `main` 執行，於 detached worktree 中本即無法提交。代理要登記之問題或待辦寫在回覆中，不直接改 `wiki/issues.md`、`wiki/todo.md`；編號由總指揮於收回時統一分配。
   - **收回與提交**：外圈查核通過後，總指揮以 `worktree.sh harvest --apply` 把歸屬內之改動套回主倉庫工作目錄（主倉庫同一檔有他人未提交之修改或補丁套不上時，腳本拒絕套用）；共用檔案之改動另存補丁，由總指揮逐項判斷後手動處理。之後逐篇完成概念頁與索引、首頁重建、編號後移之他篇論文頁重建，並依第 5、6 條一篇一個提交、一筆日誌，不得把多篇合併為一個提交。
   - **子代理參與的紀錄**（2026-11-27 經使用者同意）：留言板只是即時進度，不作紀錄。紀錄留在兩處：（1）收回後該篇之日誌條目，逐一列出參與的子代理、模型、角色（作者或審查者）、輪數與找到的問題編號；（2）子代理找到且確實改動內容之問題，登記於 `wiki/issues.md`，「發現於」寫明提出者與核對者（第七章第 4 節）。子代理不各自寫日誌。

9. **「撤回工作不刪紀錄（Undo Without Erasing Records）」**（2026-11-22 經使用者同意）：
   - 要撤回一次收錄或修改時，不得以 `git revert`、`git reset`、`git checkout <舊提交> -- <檔案>` 等方式回退整個提交或整份共用檔。只撤回內容檔（論文頁、證據表、卡片檔、網頁等）；`wiki/log.md`、`wiki/issues.md`（含 `wiki/issues/closed/`）、`wiki/todo.md` 一律保留，另追加一筆日誌寫明撤回範圍與原因，相關問題改狀態或另開新條目，不刪除。
   - `lint_wiki.py` 比對 Git 歷史：曾經提交過的日誌條目（依標題時間）與問題編號，現在找不到即報 ERROR 並指出刪除之提交。若為誤刪，經使用者同意後，日誌條目放回原時間位置並加「補記」行說明；問題條目放回原處，編號已被他筆使用時併入後繼條目之「前身」行。新問題編號以 `stage_issues.py --next-id` 取得，連日誌中出現過之編號一併排除，誤刪之編號不會被重新取用。
