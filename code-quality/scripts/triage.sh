#!/usr/bin/env bash
# Risk triage for a diff (Your Code as a Crime Scene, adapted to plain git).
# Read-only. Reports which changed files deserve the deepest review.
#
# Usage: triage.sh [base-ref] [since]
#   base-ref  branch to diff against (default: origin/HEAD, then origin/main, origin/master, main, master)
#   since     history window for hotspots and coupling (default: "12 months ago")
# Compares the merge base with the working tree, so uncommitted changes count.

set -euo pipefail

BASE="${1:-}"
SINCE="${2:-12 months ago}"
# Commits touching more files than this are bulk edits (renames, formatting) and create false coupling.
MAX_FILES_PER_COMMIT=30
# A partner must co-change in at least this share of the file's commits to be reported.
COUPLING_PCT=50
# Files with fewer commits than this in the window give no reliable coupling signal.
MIN_REVS_FOR_COUPLING=5
# A partner must have co-changed at least this many times; two coincidences are noise.
MIN_SHARED_COMMITS=3
# Diff size above which to suggest splitting (SEAG ch 9 uses ~200 lines as a ballpark).
LARGE_DIFF_LINES=400

die() { echo "triage: $*" >&2; exit 1; }

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || die "not inside a git repository"
cd "$(git rev-parse --show-toplevel)"

if [ -z "$BASE" ]; then
  BASE=$(git symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null || true)
  if [ -z "$BASE" ]; then
    for candidate in origin/main origin/master main master; do
      if git rev-parse -q --verify "$candidate" >/dev/null; then BASE=$candidate; break; fi
    done
  fi
fi
[ -n "$BASE" ] || die "no base branch found; pass one, e.g. triage.sh origin/main"
MB=$(git merge-base HEAD "$BASE") || die "no merge base between HEAD and $BASE"

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

git diff --name-only "$MB" > "$TMP/changed"
git ls-files --others --exclude-standard >> "$TMP/changed"
sort -u -o "$TMP/changed" "$TMP/changed"
[ -s "$TMP/changed" ] || { echo "No changes against $BASE (merge base ${MB:0:8})."; exit 0; }

echo "== Change size (vs $BASE, merge base ${MB:0:8}) =="
git diff --shortstat "$MB"
UNTRACKED=$(git ls-files --others --exclude-standard | wc -l | tr -d ' ')
[ "$UNTRACKED" -gt 0 ] && echo " plus $UNTRACKED untracked file(s)"
CHANGED_LINES=$(git diff --numstat "$MB" | awk '$1!="-"{s+=$1+$2} END{print s+0}')
if [ "$CHANGED_LINES" -gt "$LARGE_DIFF_LINES" ]; then
  echo "! $CHANGED_LINES changed lines: consider splitting into smaller, single-purpose changes."
fi
echo

git log --since="$SINCE" --no-merges --pretty=format:'--%aN' --name-only > "$TMP/log_authors"

awk '/^--/{au=substr($0,3); next}
     NF {revs[$0]++; k=au SUBSEP $0; if(!(k in seen)){seen[k]=1; authors[$0]++}}
     END{for(f in revs) print revs[f] "\t" authors[f] "\t" f}' "$TMP/log_authors" \
  | sort -t"$(printf '\t')" -k1,1nr > "$TMP/freq"
TOTAL_FILES=$(wc -l < "$TMP/freq" | tr -d ' ')
# Hotspot = in the top 5% by change frequency (Tornhill finds hotspots are usually 4-6% of the code).
HOT_RANK=$(( TOTAL_FILES / 20 ))
# A file changed only once or twice is not a hotspot, whatever its rank (young or quiet repos).
MIN_HOTSPOT_REVS=3
[ "$HOT_RANK" -lt 10 ] && HOT_RANK=10

echo "== Changed files: change frequency, authors, size (window: $SINCE) =="
printf '%-6s %-5s %-7s %-7s %s\n' "revs" "rank" "authors" "lines" "file"
awk -F'\t' -v hot="$HOT_RANK" -v minrevs="$MIN_HOTSPOT_REVS" 'NR==FNR{rank[$3]=FNR; revs[$3]=$1; au[$3]=$2; next}
  { f=$0; r=(f in rank)?rank[f]:"-"; flag=((f in rank) && rank[f]<=hot && revs[f]>=minrevs)?"  <- hotspot":"";
    print (f in revs?revs[f]:0) "\t" r "\t" (f in au?au[f]:0) "\t" f "\t" flag }' \
  "$TMP/freq" "$TMP/changed" \
  | sort -t"$(printf '\t')" -k1,1nr \
  | while IFS="$(printf '\t')" read -r revs rank authors f flag; do
      if [ -f "$f" ]; then lines=$(wc -l < "$f" | tr -d ' '); else lines="gone"; fi
      printf '%-6s %-5s %-7s %-7s %s%s\n' "$revs" "$rank" "$authors" "$lines" "$f" "$flag"
    done
echo "(rank among $TOTAL_FILES files changed in the window; hotspot = top $HOT_RANK. Many authors on a hotspot = highest risk.)"
echo

echo "== Files that usually change with these but are missing from the diff =="
git log --since="$SINCE" --no-merges --pretty=format:'--%h' --name-only \
  | awk -v max="$MAX_FILES_PER_COMMIT" -v pct="$COUPLING_PCT" -v minrevs="$MIN_REVS_FOR_COUPLING" -v minshared="$MIN_SHARED_COMMITS" '
      NR==FNR { changed[$0]=1; next }
      function flush(   i, j) {
        if (nf > 0 && nf <= max) {
          for (i in files) if (i in changed) {
            own[i]++
            for (j in files) if (j != i) pair[i SUBSEP j]++
          }
        }
        delete files; nf=0
      }
      /^--/ { flush(); next }
      NF    { files[$0]=1; nf++ }
      END   {
        flush()
        for (k in pair) {
          split(k, p, SUBSEP)
          if (own[p[1]] >= minrevs && pair[k] >= minshared && !(p[2] in changed) && pair[k]*100 >= pct*own[p[1]])
            printf "%3d%%  %-60s (with %s, %d of %d commits)\n", 100*pair[k]/own[p[1]], p[2], p[1], pair[k], own[p[1]]
        }
      }' "$TMP/changed" - \
  | sort -rn | head -25 > "$TMP/missing"
if [ -s "$TMP/missing" ]; then
  cat "$TMP/missing"
  echo "(Ask whether each was forgotten: registry, mapping, schema, sibling implementation, docs, fixture. A file and its own test are expected partners.)"
else
  echo "none"
fi
echo

echo "== Complexity shift in this diff (indentation: tab or 4 spaces = 1 level) =="
indent_stats() {
  awk '/^[[:space:]]*$/ {next}
       { match($0, /^[ \t]*/); s=substr($0, 1, RLENGTH); gsub(/\t/, "    ", s)
         l=length(s)/4; t+=l; n++; if (l>m) m=l }
       END { if (n) printf "%.2f %.1f %d\n", t/n, m, n; else print "0 0 0" }'
}
PRINTED=0
while IFS= read -r f; do
  [ -f "$f" ] || continue
  git cat-file -e "$MB:$f" 2>/dev/null || continue
  case "$f" in *.lock|*lock.json|*.min.*|*.snap|*.svg|*.png|*.jpg|*.pdf) continue ;; esac
  read -r bmean bmax blines < <(git show "$MB:$f" | indent_stats)
  read -r hmean hmax hlines < <(indent_stats < "$f")
  rose=$(awk -v a="$bmean" -v b="$hmean" -v c="$bmax" -v d="$hmax" 'BEGIN{print ((b-a)>=0.15 || d>c) ? 1 : 0}')
  if [ "$rose" = 1 ]; then
    printf 'mean %s -> %s, max %s -> %s, lines %s -> %s  %s\n' "$bmean" "$hmean" "$bmax" "$hmax" "$blines" "$hlines" "$f"
    PRINTED=1
  fi
done < "$TMP/changed"
[ "$PRINTED" = 1 ] && echo "(Deeper nesting in a hotspot is the warning case: push toward guard clauses, extraction or tables.)" || echo "no file got noticeably more nested"
echo

echo "== Knowledge: who knows the changed files, and are they still active? =="
git log --since="6 months ago" --no-merges --format='%aN' | sort -u > "$TMP/active"
ME=$(git config user.name || true)
COUNT=0
while IFS= read -r f; do
  [ -f "$f" ] || continue
  COUNT=$((COUNT+1)); [ "$COUNT" -gt 40 ] && { echo "(stopped after 40 files)"; break; }
  git log --since="2 years ago" --no-merges --format='%aN' -- "$f" | sort | uniq -c | sort -rn > "$TMP/owners"
  [ -s "$TMP/owners" ] || continue
  total=$(awk '{s+=$1} END{print s}' "$TMP/owners")
  top_n=$(head -1 "$TMP/owners" | awk '{print $1}')
  top=$(head -1 "$TMP/owners" | sed -E 's/^ *[0-9]+ //')
  note=""
  grep -Fxq "$top" "$TMP/active" || note="  <- main author inactive 6+ months (abandoned code: allow extra review time, ask for tests)"
  if [ -n "$ME" ] && [ "$top" != "$ME" ] && ! grep -q " $ME\$" "$TMP/owners"; then
    note="$note  <- you have no history here: ask $top to review"
  fi
  printf '%-25s %3d%% of %3d commits  %s%s\n' "$top" $((100*top_n/total)) "$total" "$f" "$note"
done < "$TMP/changed"
