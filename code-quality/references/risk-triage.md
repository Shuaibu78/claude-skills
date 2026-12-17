# Risk triage: where to look hardest

Use git history to decide which files in a diff deserve the deepest review. This adapts *Your Code as a Crime Scene* (Tornhill) to plain git. Complexity matters only where change happens: files that are both complex and changed often (hotspots) are where defects cluster. [CS 2, 3]

## 1. Run the script

    bash <this skill's dir>/scripts/triage.sh [base-ref] [since]
    # e.g. triage.sh origin/main "6 months ago"

The script is read-only and works in any git repo with bash and awk. It compares the merge base with the working tree, so uncommitted and untracked files count. Sections:

| Section | What it tells you |
|---|---|
| Change size | Past ~400 changed lines, or unrelated areas in one change: ask for a split or a stack. [SEAG 9] |
| Change frequency, authors, size | Each changed file's commit count and rank in the window, its distinct authors and current lines. `<- hotspot` marks the top 5% by frequency. |
| Missing partners | Files that co-changed with a changed file in at least 50% of its commits (at least 3 times) but aren't in this diff. Each one is a question: was it forgotten? [CS 7, 8] |
| Complexity shift | Changed files whose mean or maximum indentation rose against the base. Indentation is a language-neutral proxy for nesting complexity. [CS 6] |
| Knowledge | Each changed file's main author over 2 years and their share of commits. Flags an inactive main author (abandoned code) and files where you have no history. [CS 12, 13] |

## 2. Reading the signals

- **A hotspot with many authors** is the highest-risk combination. Author count and the number of minor contributors predict defects. [CS 12]
- **High frequency on a tiny file** is usually config or glue and is expected. Judge hotspots by name and shape: logic hiding in a "config" or "utils" file is the real find. **Large but rarely changed** code is dormant risk and a low priority. [CS 2, 5]
- **Missing partners:**
  - a file and its own test is expected coupling;
  - a producer and consumer pair may be fine;
  - coupling across module boundaries with no explicit dependency usually means copy-paste or a concept that isn't encapsulated. Fix that, or at least make sure this change updated both sides. [CS 7, 8]
- **Complexity rising inside a hotspot** is the warning trend. Total lines rising with the mean flat means code was added; the mean rising means existing code got more convoluted. [CS 6]
- **Abandoned code** (the main author has gone): allow extra review time and ask for characterization tests before changes. [CS 13; WELC 13]
- **You are not the main author of a hotspot:** add the main author as a reviewer. [CS 13]
- **Never use these numbers to rank or judge people.** They are for routing attention. [CS 13]

## 3. Review depth per file

| Signals | Depth |
|---|---|
| Hotspot AND (many authors, abandoned, or you're a minor contributor) AND (missing partners or rising complexity) | **Deepest:** read the whole file, not just the hunks. Ask for tests of the touched behaviour, add the main author as reviewer, and consider asking for a refactor-first or smaller change. |
| Hotspot only | **Deep:** read the whole file. Check cohesion (does this add a new responsibility to a hot file?) and its tests. |
| Not a hotspot, but missing partners | **Targeted:** ask about the missing files. |
| Stable file, narrow edit | Normal line-level review. |
| Generated files, lockfiles, snapshots, bulk renames or formatting | Skim. Verify the generator or the rule rather than the lines. |

Security-sensitive code (auth, payments, uploads, parsing, admin) always gets deep review, whatever its history. [OWASP]

## 4. Manual commands

Setup:

    BASE=origin/main; MB=$(git merge-base HEAD "$BASE"); SINCE="12 months ago"

Hotspots in the whole repo (revisions and current lines):

    git log --since="$SINCE" --no-merges --name-only --pretty=format: | grep -v '^$' \
      | sort | uniq -c | sort -rn | head -40 \
      | while read -r n f; do [ -f "$f" ] && printf '%s\t%s\t%s\n' "$n" "$(wc -l < "$f" | tr -d ' ')" "$f"; done

Churn (lines added and deleted) per file. This is more robust than commit counts when commit styles differ:

    git log --since="$SINCE" --no-merges --numstat --pretty=format: \
      | awk 'NF==3 && $1!="-" {a[$3]+=$1; d[$3]+=$2} END{for(f in a) print a[f]+d[f], a[f], d[f], f}' | sort -rn | head -30

What changes with file `F`:

    git log --no-merges --since="$SINCE" --pretty=format:'--%h' --name-only \
    | awk -v t="$F" '/^--/{if(hit&&nf<=30)for(i in fs)c[i]++; delete fs; nf=0; hit=0; next}
        NF{fs[$0]=1; nf++; if($0==t)hit=1}
        END{if(hit&&nf<=30)for(i in fs)c[i]++; for(i in c) if(i!=t) printf "%d %.0f%% %s\n", c[i], 100*c[i]/c[t], i}' \
    | sort -rn | head -15

Who knows `F`, and who owns its surviving lines. Pass `HEAD` and `</dev/null` to `shortlog` in scripts, or it waits on stdin:

    git shortlog -sn --no-merges --since="2 years ago" HEAD -- "$F" </dev/null
    git blame --line-porcelain -- "$F" | sed -n 's/^author //p' | sort | uniq -c | sort -rn

Fix-prone files. This approximates a bug database and depends on commit-message habits:

    git log --since="$SINCE" --no-merges -i -E --grep='^(fix|hotfix|revert)|\bbug\b' --name-only --pretty=format: \
      | grep -v '^$' | sort | uniq -c | sort -rn | head -20

History of one function before you change a "weird" line:

    git log -L :functionName:path/to/file --no-merges

## 5. Limits

- **Renames and moves reset history,** so a moved file looks new.
- **Squash merges and young repos** give weak signals. Fall back on size and judgement.
- **Author aliases split counts** (one person under two names). Add a `.mailmap`.
- **Bulk commits** (formatting, renames) create false coupling. The script ignores commits touching more than 30 files.
- **Coupling counted per commit** misses work split across commits. For multi-team work, group commits by day.
- **A mass re-indent** breaks the indentation trend.
- **The window is a judgement call:** shorten it when the team's focus has shifted.
