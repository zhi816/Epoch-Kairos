#!/usr/bin/env bash
# scripts/safe_commit_push.sh: Atomic Commit-and-Push Guardian for Epoch-Kairos and Mine-RAW
# Rule 1: Whenever changes are committed, they MUST be pushed immediately.
# Rule 5: Commit ONLY your own changes. Several AIs share one working tree, so this script
#         never runs `git add -A` / `git add .`; every path must be listed explicitly, and
#         wiki/log.md is staged entry by entry (only entries whose 執行代理 matches --agent).
# Zero emoji constraint strictly enforced.

set -e

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# 找一個真的能執行的 Python（Windows 的 python3 可能是微軟商店的空殼，執行後無作用）。
PY=""
for cand in python3 python py; do
  if command -v "$cand" >/dev/null 2>&1 && "$cand" -c "import sys" >/dev/null 2>&1; then PY="$cand"; break; fi
done

usage() {
  echo "Usage: $0 \"<commit_message>\" <main|raw> --agent \"<執行代理名稱>\" [--log-heading \"<exact heading>\"] [--issue EK-NNN ...] [--todo TD-NNN ...] -- <path> [<path> ...]"
  echo ""
  echo "  main | raw   要提交的倉庫：main 為 Epoch-Kairos，raw 為 raw/ 內的 Mine-RAW。"
  echo "               兩邊都有修改時請分別執行兩次（各自列出自己的檔案）。"
  echo "  --agent      執行代理名稱的一部分（例如 \"Claude Code\"、\"Codex\"、\"Antigravity\"），"
  echo "               用來挑出 wiki/log.md 中自己寫的條目。列出 wiki/log.md 時為必填。"
  echo "  --log-heading  只提交指定的新日誌標題；可重複使用，供同代理多個工作階段並行時精確選取。"
  echo "  --issue      提交 wiki/issues.md 時必填：只提交這些編號的條目（可重複）；其他代理的修改留在工作目錄。"
  echo "  --todo       提交 wiki/todo.md 時必填：只提交這些編號的條目新增、修改或刪除（可重複）。"
  echo "  --allow-stale-log  允許日誌標題時間早於現在 60 分鐘以上（僅限推送失敗後重試等情形）。"
  echo "               日誌標題時間一律先以 scripts/log_time.py 取得；晚於現在 5 分鐘以上會被擋下。"
  echo "  -- <path>    只會提交這些路徑（相對於該倉庫根目錄）。不接受 '.'、'-A' 或倉庫根目錄。"
  echo ""
  echo "Example: $0 \"docs(design): update DESIGN.md\" main --agent \"Claude Code\" -- DESIGN.md wiki/log.md"
  echo "Example: $0 \"feat(raw): add translated pdf\" raw --agent \"Codex\" -- my-focus/英文論文/foo.pdf"
  exit 1
}

[ $# -ge 4 ] || usage
COMMIT_MSG="$1"; TARGET="$2"; shift 2
AGENT=""
LOG_HEADINGS=()
ALLOW_STALE=""
ISSUES=()
TODOS=()
while [ $# -gt 0 ] && [ "$1" != "--" ]; do
  case "$1" in
    --agent) AGENT="$2"; shift 2 ;;
    --log-heading) LOG_HEADINGS+=("$2"); shift 2 ;;
    --allow-stale-log) ALLOW_STALE="--allow-stale"; shift ;;
    --issue) ISSUES+=("$2"); shift 2 ;;
    --todo) TODOS+=("$2"); shift 2 ;;
    *) echo "Unknown option '$1'."; usage ;;
  esac
done
[ "$1" = "--" ] || usage
shift
[ $# -gt 0 ] || { echo "ERROR: 未列出任何要提交的檔案。"; usage; }
PATHS=("$@")

case "$TARGET" in
  main) REPO_NAME="Epoch-Kairos (Main)"; REPO_PATH="$REPO_ROOT" ;;
  raw)  REPO_NAME="Mine-RAW (Private)";  REPO_PATH="$REPO_ROOT/raw" ;;
  *) echo "Unknown target '$TARGET'. Expected 'main' or 'raw'."; usage ;;
esac

echo "=================================================="
echo "Atomic Commit-and-Push Guardian"
echo "Timestamp: $(date '+%Y-%m-%d %H:%M:%S')"
echo "Target: $REPO_NAME"
echo "Agent: ${AGENT:-（未指定）}"
echo "Message: $COMMIT_MSG"
echo "=================================================="

[ -d "$REPO_PATH/.git" ] || { echo "ERROR: Git directory not found at $REPO_PATH."; exit 1; }
cd "$REPO_PATH"

BRANCH=$(git branch --show-current)
if [ "$BRANCH" != "main" ]; then
  echo "ERROR: target '$TARGET' only pushes origin/main, but current branch is '${BRANCH:- (detached HEAD)}'. Switch to main and retry."
  exit 1
fi

reset_paths() {
  local P
  local -a LITERAL_PATHS=()
  for P in "$@"; do LITERAL_PATHS+=(":(literal)${P//\\//}"); done
  git reset -q -- "${LITERAL_PATHS[@]}"
}

# Validate the complete list before staging anything. Git treats directory
# arguments recursively, so only explicit relative file paths are accepted.
for I in "${!PATHS[@]}"; do PATHS[$I]="${PATHS[$I]//\\//}"; done
for P in "${PATHS[@]}"; do
  if [[ -z "$P" || "$P" == *$'\n'* || "$P" == *$'\r'* || "$P" == "." || "$P" == "./" || "$P" == "-A" || "$P" == "--all" || "$P" == "*" || "$P" == /* || "$P" == ".." || "$P" == ../* || "$P" == */.. || "$P" == */../* || "$P" == *":("* ]]; then
    echo "ERROR: 不接受路徑 '$P'；請列出倉庫內單一檔案的相對路徑。"
    exit 1
  fi
  if [[ "$P" =~ ^[A-Za-z]: ]] || [[ -d "$REPO_PATH/$P" ]]; then
    echo "ERROR: '$P' 是絕對路徑或資料夾；為避免遞迴暫存他人檔案，請逐一列出倉庫內檔案。"
    exit 1
  fi
  if ! INDEX_PATHS=$(git ls-files -- ":(literal)$P"); then
    echo "ERROR: 無法確認 '$P' 是否為單一檔案路徑；為安全起見已中止。" >&2
    exit 1
  fi
  if [ -n "$INDEX_PATHS" ] && [ "$INDEX_PATHS" != "$P" ]; then
    echo "ERROR: '$P' 對應到索引中的資料夾內容；請逐一列出檔案。"
    exit 1
  fi
done

# 0. 索引必須是乾淨的：若已有別人暫存的檔案，提交會把它們一起帶走。
PRESTAGED=$(git diff --cached --name-only)
if [ -n "$PRESTAGED" ]; then
  echo "ERROR: 暫存區已有檔案（可能是其他代理暫存的），為避免誤提交，已中止："
  echo "$PRESTAGED" | sed 's/^/    /'
  echo "請確認這些檔案的歸屬；若確定是自己的，請把它們加入 -- 之後的清單並先執行 git reset 清空暫存區。"
  exit 1
fi

# Fetch before staging or creating a local commit. If .git/FETCH_HEAD or the
# network is unavailable, stop before leaving a new unpushed commit behind.
echo "    提交前先更新 origin/main..."
if ! git fetch origin main --quiet; then
  echo "ERROR: 提交前更新 origin/main 失敗；尚未建立本次提交。" >&2
  exit 1
fi

# 1. 只暫存明確列出的路徑；日誌逐條暫存。
for P in "${PATHS[@]}"; do
  case "$P" in
    .|./|-A|--all|'*') echo "ERROR: 不接受 '$P'；請逐一列出自己的檔案。"; exit 1 ;;
  esac
  if [ "$P" = "wiki/log.md" ] && [ "$TARGET" = "main" ]; then
    [ -n "$AGENT" ] || { echo "ERROR: 提交 wiki/log.md 時必須以 --agent 指定執行代理名稱。"; exit 1; }
    [ -n "$PY" ] || { echo "ERROR: 找不到 python，無法逐條暫存日誌。"; exit 1; }
    STAGE_ARGS=("$AGENT")
    for H in "${LOG_HEADINGS[@]}"; do STAGE_ARGS+=(--heading "$H"); done
    if [ -n "$ALLOW_STALE" ]; then STAGE_ARGS+=("$ALLOW_STALE"); fi
    if ! PYTHONIOENCODING=utf-8 "$PY" "$SCRIPT_DIR/stage_log.py" "${STAGE_ARGS[@]}"; then
      # 暫存區在步驟 0 已確認為乾淨，這裡把本次已暫存的路徑還原，避免留給下一位代理。
      reset_paths "${PATHS[@]}" 2>/dev/null || true
      echo "ERROR: 日誌暫存失敗（見上方訊息），已還原本次暫存，未提交任何內容。"
      exit 1
    fi
  elif [ "$P" = "wiki/issues.md" ] && [ "$TARGET" = "main" ]; then
    if [ ${#ISSUES[@]} -eq 0 ]; then
      reset_paths "${PATHS[@]}" 2>/dev/null || true
      echo "ERROR: 提交 wiki/issues.md 時必須以 --issue EK-NNN 列出自己修改的問題編號（可重複），已還原本次暫存。"
      exit 1
    fi
    if ! PYTHONIOENCODING=utf-8 "$PY" "$SCRIPT_DIR/stage_issues.py" "${ISSUES[@]}"; then
      reset_paths "${PATHS[@]}" 2>/dev/null || true
      echo "ERROR: 問題清單暫存失敗（見上方訊息），已還原本次暫存，未提交任何內容。"
      exit 1
    fi
  elif [ "$P" = "wiki/todo.md" ] && [ "$TARGET" = "main" ]; then
    if [ ${#TODOS[@]} -eq 0 ]; then
      reset_paths "${PATHS[@]}" 2>/dev/null || true
      echo "ERROR: 提交 wiki/todo.md 時必須以 --todo TD-NNN 列出自己新增、修改或刪除的待辦編號（可重複），已還原本次暫存。"
      exit 1
    fi
    if ! PYTHONIOENCODING=utf-8 "$PY" "$SCRIPT_DIR/stage_todo.py" "${TODOS[@]}"; then
      reset_paths "${PATHS[@]}" 2>/dev/null || true
      echo "ERROR: 待辦清單暫存失敗（見上方訊息），已還原本次暫存，未提交任何內容。"
      exit 1
    fi
  else
    git add -- ":(literal)$P"
  fi
done

echo "    即將提交的檔案："
git diff --cached --stat | sed 's/^/    /'

# 2. 先提交自己的修改。
if git diff --cached --quiet; then
  echo "    暫存區沒有變更，不建立新提交。"
else
  # 其他 git 程序可能短暫持有 .git/index.lock：遇此錯誤稍候重試，最多 5 次。
  COMMIT_OK=0
  for ATTEMPT in 1 2 3 4 5; do
    if COMMIT_ERR=$(git commit -q -m "$COMMIT_MSG" 2>&1); then COMMIT_OK=1; break; fi
    case "$COMMIT_ERR" in *index.lock*) sleep "$ATTEMPT" ;; *) break ;; esac
  done
  if [ "$COMMIT_OK" -ne 1 ]; then
    echo "$COMMIT_ERR" >&2
    reset_paths "${PATHS[@]}" 2>/dev/null || true
    echo "ERROR: 建立提交失敗（見上方 git 訊息），已還原本次暫存，未提交任何內容；排除原因後重新執行。"
    exit 1
  fi
  echo "    已建立提交：$(git log --oneline -1)"
fi

# 3. 再與遠端合流。--autostash 會暫時收起工作目錄中其他代理尚未提交的修改，合流後放回。
BEHIND=$(git rev-list --count HEAD..origin/main)
only_log_conflict() { [ "$(git diff --name-only --diff-filter=U)" = "wiki/log.md" ]; }
if [ "$BEHIND" -gt 0 ]; then
  echo "    遠端領先 $BEHIND 個提交，進行三方合併..."
  if ! git merge --autostash --no-edit origin/main; then
    if [ "$TARGET" = "main" ] && [ -n "$PY" ] && only_log_conflict; then
      echo "    只有 wiki/log.md 衝突，依 append-only 原則自動合併（保留所有條目、依時間排序）..."
      PYTHONIOENCODING=utf-8 "$PY" "$SCRIPT_DIR/merge_log.py"
      git add wiki/log.md
      if ! git commit -q --no-edit; then
        echo "ERROR: 日誌衝突已整理，但合併提交失敗；請保留現況並人工處理。" >&2
        exit 1
      fi
    else
      echo "ERROR: 合併衝突。請依 git-sync-guardian 之 references/sop.md SOP-3 人工排解並完成合併提交後再執行 git push origin main。"
      echo "       若有 autostash，請以 git stash list 確認並還原。"
      exit 1
    fi
  fi
  # 放回 autostash（其他代理未提交的修改）時若在日誌上衝突，同樣依 append-only 合併，
  # 並清空暫存區，讓那些修改維持「未暫存」，留給它們的主人自己提交。
  if [ -n "$(git diff --name-only --diff-filter=U)" ]; then
    if [ -n "$PY" ] && only_log_conflict && git stash list | head -1 | grep -q 'autostash'; then
      echo "    放回其他代理的未提交修改時 wiki/log.md 衝突，自動併入..."
      PYTHONIOENCODING=utf-8 "$PY" "$SCRIPT_DIR/merge_log.py"
      git reset -q
      git stash drop -q
    else
      echo "ERROR: 放回未提交修改時發生衝突，修改仍保存在 git stash 中；請人工處理後再推送。"
      exit 1
    fi
  fi
  git reset -q   # 放回的修改可能被加入暫存區，一律清空，避免下次提交誤帶他人檔案
fi

# 4. 推送並確認對齊。
AHEAD=$(git rev-list --count origin/main..HEAD)
if [ "$AHEAD" -gt 0 ]; then
  echo "    推送 $AHEAD 個提交到 origin main..."
  git push origin main
fi
git fetch origin main --quiet
AHEAD_AFTER=$(git rev-list --count origin/main..HEAD)
if [ "$AHEAD_AFTER" -eq 0 ]; then
  echo "    Success: Fully synchronized with origin/main (Ahead: 0)."
else
  echo "    ERROR: Push failed or local still ahead by $AHEAD_AFTER commit(s)."
  exit 1
fi

REMAINING=$(git status --porcelain)
if [ -n "$REMAINING" ]; then
  echo "    工作目錄仍有未提交的修改（可能屬於其他代理，本腳本不會處理）："
  echo "$REMAINING" | sed 's/^/    /'
fi
echo "=================================================="
