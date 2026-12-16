#!/usr/bin/env bash
# GitHub writes for the /t:* skills: issue comments, sub-issues, pushes and PRs. Run only after the user's yes.
# No skill pre-approves this script, so Claude Code also asks before each run, in auto mode too (hooks/hooks.json):
# a second check on every write, unless the user has allowed the script for good. Never exits non-zero.
#
#   gh-write.sh [--at <dir>] --post out/comment-<kind>.md [--edit <comment url> | --supersedes <comment url> [--part]] -- <ref>
#             lint, post the file as a comment on the ticket's issue, record its URL in ticket.md › Thread
#   gh-write.sh [--at <dir>] --subissue out/subissue-<story id>.md -- <epic ref>
#             lint, create the story's issue (title: the file's "# <title>" line), link it under the epic, fill ## Stories
#   gh-write.sh [--at <dir>] --open-pr out/pr-<repo>.md [--draft | --ready] -- <ref>
#             lint, push the repo's ticket branch, open its PR (or update the one in ticket.md › Repos), record the URL.
#             A new PR opens ready unless --draft. An update keeps its draft state unless --draft or --ready says otherwise.
#   Each records what it wrote in ticket.md and sets its updated: line.
#   --dry, or T_DRY=1: print the git push and gh calls instead of making them, and change no file.
set -u
. "$(cd "$(dirname "$0")" && pwd)/ticket.sh"  # the context: top, profile, github, the ticket folder ($dir), lint_files, pr_row

[ -n "$post$openpr$subissue" ] || { echo "gh-write.sh: give --post, --subissue or --open-pr, then -- <ref>"; exit 0; }
verb=POSTED; [ -n "$subissue" ] && verb=CREATED; [ -n "$openpr" ] && verb=OPENED
[ -n "$dir" ] && [ -f "$dir/ticket.md" ] || { echo "NOT $verb: no ticket folder for ${ref:-(no ref: -- <id>)}"; exit 0; }
[ -n "$gh_repo" ] || { echo "NOT $verb: $(no_repo)"; exit 0; }
R="$gh_host/$gh_repo" today=$(date +%Y-%m-%d) dry=${T_DRY:-}$dryrun
err=$(mktemp) body=$(mktemp); trap 'rm -f "$err" "$body"' EXIT

out_file() { # out_file <name>: its full path, only for a .md file in this ticket's out/ folder
  local f=$1 o
  case "$f" in /*) ;; out/*) f="$dir/$f" ;; *) f="$dir/out/$f" ;; esac
  o=$(cd "$dir/out" 2>/dev/null && pwd -P) || return 0
  [ -f "$f" ] && [ "$(cd "$(dirname "$f")" && pwd -P)" = "$o" ] && case "$f" in *.md) echo "$o/$(basename "$f")" ;; esac
}
lint_one() { # lint_one <file>: true when clean; otherwise prints what to fix
  local o; o=$(lint_files "$1") && return 0
  printf '%s\n' "$o"
  echo "NOT $verb: resolve each line above per rules › Text for GitHub (a path: resolve it, or say in that line that it's local; a secret: remove it), then run again."
  return 1
}
gh_() { # gh_ <args>: gh's stdout; its error in $err; under T_DRY, print the call instead
  if [ -n "$dry" ]; then echo "DRY gh $*" >&2; return 0; fi
  gh "$@" 2>"$err"
}
why() { head -3 "$err" | tr '\n' ' '; }
body_of() { # body_of <file>: write the body, without its "# <title>" line, to $body
  tail -n +2 "$1" | awk 'NF { p = 1 } p' > "$body"
}

# --- an issue comment -------------------------------------------------------------------------
if [ -n "$post" ]; then
  f=$(out_file "$post"); [ -n "$f" ] || { echo "NOT POSTED: $post is not a .md file in $dir/out/"; exit 0; }
  lint_one "$f" || exit 0
  iss=$(fm "$dir/ticket.md" id); case "$iss" in */*) iss=$(fm "$dir/ticket.md" parent) ;; esac
  case "$iss" in ''|*[!0-9]*) echo "NOT POSTED: ticket.md has no issue id (or parent, for a story without one)"; exit 0 ;; esac
  target='' note=''
  if [ -n "$edit" ]; then
    url=$(gh_ api -X PATCH "repos/$gh_repo/issues/comments/${edit##*issuecomment-}" -F "body=@$f" --jq .html_url) ||
      { echo "NOT POSTED: $(why)"; exit 0; }
    [ -n "$dry" ] && url=$edit
    target=$edit note="edited $today"
  else
    url=$(gh_ issue comment "$iss" -R "$R" --body-file "$f") || { echo "NOT POSTED: $(why)"; exit 0; }
    [ -n "$dry" ] && url="https://$R/issues/$iss#issuecomment-(new)"
    case "$url" in https://*) ;; *) echo "NOT POSTED: ${url:-gh gave no URL}"; exit 0 ;; esac
    if [ -n "$sup" ]; then # banner the comment this one replaces; its text stays below the banner
      cid=${sup##*issuecomment-}; target=$sup
      if old=$(gh_ api "repos/$gh_repo/issues/comments/$cid" --jq .body); then
        case "$old" in '> **Superseded'*) note="superseded${part:+ in part} $today" ;;
          *) title=$(grep -m1 '^## ' "$f" | sed 's/^## //'); tmp=$(mktemp)
             printf '> **Superseded%s by [%s](%s):** %s\n\n%s\n' "${part:+ in part}" "${title%%:*}" "$url" "${title#*: }" "$old" > "$tmp"
             if gh_ api -X PATCH "repos/$gh_repo/issues/comments/$cid" -F "body=@$tmp" >/dev/null; then note="superseded${part:+ in part} $today"
             else echo "NOT BANNERED: $sup kept its text, unmarked ($(why)). Add the banner by hand."; fi
             rm -f "$tmp" ;;
        esac
      else echo "NOT BANNERED: couldn't read $sup ($(why)); it is unchanged. Add the banner by hand."; fi
    fi
  fi
  k=$(basename "$f" .md); k=${k#comment-}; k=${k%-r[0-9]*}
  echo "posted: $url${note:+ ($note: $target)}"
  if [ -n "$dry" ]; then echo "DRY: would record it in ticket.md › Thread"; exit 0; fi
  python3 - "$dir/ticket.md" "$k" "$today" "$url" "$target" "$note" "${edit:+edit}" <<'PY'
import sys
path, kind, date, url, target, note, is_edit = sys.argv[1:8]
lines = open(path).read().split("\n")
if "## Thread" not in lines:  # an older ticket.md: add the section before Decisions, or at the end
    at = lines.index("## Decisions") if "## Decisions" in lines else len(lines)
    lines[at:at] = ["## Thread", "| kind | date | url | note |", "|---|---|---|---|", ""]
s = lines.index("## Thread"); e = s + 1
while e < len(lines) and not lines[e].startswith("## "): e += 1
rows = [i for i in range(s + 1, e) if lines[i].startswith("|")]
for i in rows:
    if target and note and target in lines[i]:
        cells = [c.strip() for c in lines[i].strip().strip("|").split("|")]
        cells += [""] * (4 - len(cells))
        cells[3] = "; ".join(x for x in (cells[3], note) if x)
        lines[i] = "| " + " | ".join(cells[:4]) + " |"
if not is_edit:
    lines.insert(rows[-1] + 1 if rows else s + 1, "| %s | %s | %s | |" % (kind, date, url))
open(path, "w").write("\n".join(lines))
PY
  bump "$dir/ticket.md"
  echo "ticket.md › Thread updated: Read ticket.md again before editing it."
  exit 0
fi

# --- a story's sub-issue ----------------------------------------------------------------------
if [ -n "$subissue" ]; then
  f=$(out_file "$subissue"); [ -n "$f" ] || { echo "NOT CREATED: $subissue is not a .md file in $dir/out/"; exit 0; }
  [ "$(fm "$dir/ticket.md" lane)" = epic ] || { echo "NOT CREATED: #$num is not an epic (ticket.md › lane)"; exit 0; }
  title=$(sed -n '1s/^# *//p' "$f")
  [ -n "$title" ] || { echo "NOT CREATED: the first line of $(basename "$f") must be '# <issue title>'"; exit 0; }
  lint_one "$f" || exit 0
  sid=$(basename "$f" .md); sid=$(lc "${sid#subissue-}")
  has=$(awk -F'|' -v s="$sid" '/^## / { on = ($0 ~ /^## Stories/); next }
    on && /^\|/ { a = $2; c = $4; gsub(/[ \t`]/, "", a); gsub(/[ \t`]/, "", c); if (tolower(a) == s) { print (c ~ /^#[0-9]+$/ ? c : "-"); exit } }' "$dir/ticket.md")
  [ -n "$has" ] || { echo "NOT CREATED: ticket.md › Stories has no row $sid"; exit 0; }
  [ "$has" = - ] || { echo "NOT CREATED: $sid already has $has"; exit 0; }
  body_of "$f"; url=$(gh_ issue create -R "$R" --title "$title" --body-file "$body") || { echo "NOT CREATED: $(why)"; exit 0; }
  [ -n "$dry" ] && url="https://$R/issues/(new)"
  n=${url##*/}; case "$n" in ''|*[!0-9]*) [ -n "$dry" ] || { echo "NOT CREATED: ${url:-gh gave no URL}"; exit 0; } ;; esac
  echo "created: $url ($sid: $title)"
  if id=$(gh_ api "repos/$gh_repo/issues/$n" --jq .id) && gh_ api -X POST "repos/$gh_repo/issues/$num/sub_issues" -F "sub_issue_id=${id:-0}" >/dev/null
  then echo "linked: #$n is a sub-issue of #$num"
  else echo "NOT LINKED: $(why). Link #$n under #$num by hand (the issue's Development › Sub-issues)."; fi
  if [ -n "$dry" ]; then echo "DRY: would record #<new> in ticket.md › Stories › $sid"; exit 0; fi
  python3 - "$dir/ticket.md" "$sid" "#$n" <<'PY'
import sys
path, sid, iss = sys.argv[1:4]
ls, on = open(path).read().split("\n"), False
for i, l in enumerate(ls):
    if l.startswith("## "): on = l.startswith("## Stories"); continue
    c = l.strip().strip("|").split("|")
    if on and l.strip().startswith("|") and len(c) > 2 and c[0].strip().strip("`").lower() == sid:
        c[2] = " %s " % iss; ls[i] = "|" + "|".join(c) + "|"; break
open(path, "w").write("\n".join(ls))
PY
  bump "$dir/ticket.md"
  echo "ticket.md › Stories updated: Read ticket.md again before editing it."
  exit 0
fi

# --- a PR -------------------------------------------------------------------------------------
[ -z "$draft" ] || [ -z "$ready" ] || { echo "NOT OPENED: give --draft or --ready, not both"; exit 0; }
f=$(out_file "$openpr"); [ -n "$f" ] || { echo "NOT OPENED: $openpr is not a .md file in $dir/out/"; exit 0; }
title=$(sed -n '1s/^# *//p' "$f")
[ -n "$title" ] || { echo "NOT OPENED: the first line of $(basename "$f") must be '# <PR title>'"; exit 0; }
lint_one "$f" || exit 0
name=$(basename "$f" .md); name=${name#pr-}
row=$(pr_row find "$dir/ticket.md" "$name")
[ -n "$row" ] || { echo "NOT OPENED: ticket.md › Repos has no row for $name (out/pr-<name>.md: the profile's Repos name, or the repo's folder name)"; exit 0; }
IFS='|' read -r path branch wt pr <<< "$row"
d=$(abs_of "${wt:-$path}")
[ -d "$d" ] || { echo "NOT OPENED: directory not found: $d"; exit 0; }
[ -n "$branch" ] || { echo "NOT OPENED: ticket.md › Repos has no branch for $path"; exit 0; }
git -C "$d" rev-parse -q --verify "refs/heads/$branch" >/dev/null || { echo "NOT OPENED: branch $branch does not exist in $path"; exit 0; }
g=$(git -C "$d" rev-parse --show-toplevel 2>/dev/null)
same=$(repos_rows "$dir/ticket.md" | while IFS='|' read -r p2 b2 w2 rest; do
  [ "$p2" = "$path" ] && continue; [ "$b2" = "$branch" ] || continue
  [ "$(git -C "$(abs_of "${w2:-$p2}")" rev-parse --show-toplevel 2>/dev/null)" = "$g" ] && printf '%s ' "$p2"; done)
[ -z "$same" ] || { echo "NOT OPENED: Repos rows $path and ${same% } are one repo on one branch, so one PR: make them one row (the repo's root) and write one body."; exit 0; }
b=$(base_of "$d"); b=${b#origin/}; b=${b#upstream/}
[ -n "$b" ] || { echo "NOT OPENED: the base branch of $path is unknown: set base: in the profile, or run git remote set-head origin -a"; exit 0; }
def=$(git -C "$d" symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null); def=${def#origin/}
[ "$branch" != "$b" ] && [ "$branch" != "${def:-$b}" ] || { echo "NOT OPENED: the ticket branch is $branch, the base itself: work on a branch of its own (ticket.md › Repos)"; exit 0; }
origin=$(remote_of "$d"); up=$(remote_of "$d" upstream)
[ -n "$origin" ] || { echo "NOT OPENED: $path has no GitHub origin remote"; exit 0; }
to=$origin head=$branch  # where the PR goes: a fork's upstream, or the issue's repo when this is the top repo's fork
if [ -n "$up" ]; then to=$up
elif [ "$g" = "$top" ] && [ "$(lc "$origin")" != "$(lc "$R")" ] && [ "${origin##*/}" = "${R##*/}" ]; then to=$R; fi
[ "$(lc "$to")" = "$(lc "$origin")" ] || { fo=${origin#*/}; head="${fo%%/*}:$branch"; }
id=$(fm "$dir/ticket.md" id)
close='(close[sd]?|fix(e[sd])?|resolve[sd]?)'
case "$id" in */*)
  grep -qiE "(^|[^[:alnum:]_])$close #$(fm "$dir/ticket.md" parent)([^0-9]|\$)" "$f" && { echo "NOT OPENED: this story has no issue of its own, so its PR must not close the epic: write Part of #$(fm "$dir/ticket.md" parent)"; exit 0; } ;;
esac
if [ "$(lc "$to")" != "$(lc "$R")" ] && grep -qiE "(^|[^[:alnum:]_])$close #[0-9]" "$f"; then
  echo "NOT OPENED: this PR goes to ${to#*/}, and the issue lives in $gh_repo: write Closes $gh_repo#${id%%/*} (or Part of $gh_repo#…), not #…"; exit 0; fi
if [ -n "$dry" ]; then echo "DRY git -C $d push -u origin $branch" >&2
else out=$(git -C "$d" push -u origin "$branch" 2>&1) || { echo "NOT OPENED: git push failed:"; printf '%s\n' "$out" | tail -5; exit 0; }; fi
if [ -n "$pr" ]; then
  st=$(gh_ pr view "$pr" --json state --jq .state) || { echo "NOT UPDATED: $(why)"; exit 0; }
  [ -n "$dry" ] || [ "$st" = OPEN ] || { echo "NOT UPDATED: $pr is $st. To open a new PR, clear its cell in ticket.md › Repos and run again."; exit 0; }
else # a PR someone opened for this branch without recording it
  fo=${origin#*/}
  pr=$(gh_ pr list -R "$to" --head "$branch" --state open --json url,headRepositoryOwner \
         --jq "[.[] | select(.headRepositoryOwner.login == \"${fo%%/*}\")][0].url // empty")
fi
mode=${draft:+, draft}
if [ -n "$pr" ]; then
  body_of "$f"; gh_ pr edit "$pr" --title "$title" --body-file "$body" >/dev/null || { echo "NOT UPDATED: $(why)"; exit 0; }
  url=$pr act=updated
  if [ -n "$draft$ready" ]; then # the user's answer to "ready or draft?"; with neither flag, the PR keeps its state
    gh_ pr ready "$pr" ${draft:+--undo} >/dev/null || echo "NOT CHANGED: $pr was to become ${draft:+a draft}${ready:+ready for review}: $(why)"
  fi
  if [ -n "$dry" ]; then mode=${draft:+, draft}${ready:+, ready}
  else # what GitHub says now, not what was asked
    case "$(gh_ pr view "$pr" --json isDraft --jq .isDraft)" in true) mode=', draft' ;; false) mode=', ready' ;; *) mode=", draft or ready: unknown ($(why))" ;; esac
  fi
else
  body_of "$f"; url=$(gh_ pr create -R "$to" --base "$b" --head "$head" --title "$title" --body-file "$body" ${draft:+--draft}) ||
    { echo "NOT OPENED: $(why)"; exit 0; }
  [ -n "$dry" ] && url="https://$to/pull/(new)"
  url=$(printf '%s\n' "$url" | grep -o 'https://[^ ]*/pull/[^ ]*' | tail -1) act=opened
  [ -n "$url" ] || { echo "NOT OPENED: gh gave no PR URL"; exit 0; }
fi
echo "$act: $url ($path: $head → ${to#*/} $b$mode)"
if [ -n "$dry" ]; then echo "DRY: would record it in ticket.md › Repos"; exit 0; fi
pr_row set "$dir/ticket.md" "$path" "$url"; bump "$dir/ticket.md"
echo "ticket.md › Repos updated: Read ticket.md again before editing it."
exit 0
