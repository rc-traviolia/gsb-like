#!/usr/bin/env bash
# Doc check. For every changed file outside docs/ and the exempt tooling paths:
#   1. Ownership: a doc must list the file's path in its "## Location" section.
#   2. Update: when the Location section of a doc other than docs/environment.md
#      lists the file, the text of that doc must change. Whitespace does not count.
#   3. Source: a file under a path in the "## Source" section of
#      docs/environment.md must be listed by a doc under docs/technical/. A file
#      that no technical doc lists passes only when that section lists a path.
# And across the whole repository:
#   4. Rule IDs: every rule in a business doc is implemented by a technical doc,
#      and every ID that a technical doc cites is defined in a business doc. A
#      business doc with rules has an "ID prefix:" line above them.
#
# Modes:
#   tree           Checks the working tree against HEAD, including untracked
#                  files. An agent runs this before it finishes a task.
#   staged         git pre-commit. Checks the index against HEAD.
#   base <commit>  Server check. Checks HEAD against its merge base with <commit>.
#   audit          Checks every file in the working tree, changed or not, for
#                  checks 1, 3 and 4. Also reports a file that several technical
#                  docs list, and a path under docs/contracts/ that a doc names
#                  and that does not exist. Advisory: findings do not fail it.
# Exit 1 when a check fails or when git or awk fails, which blocks the commit or
# fails the server check.
#
# Starting a process is slow on Windows, so this runs four git commands and one
# awk program whatever the size of the repository.
set -u -o pipefail
mode="${1:-staged}"
cd "${0%/*}/.." || exit 1

# old: the commit the change is compared with. tree: the commit that holds the
# change, or empty when the change is in the index or the working tree. old is
# empty before the first commit.
old="$(git rev-parse -q --verify HEAD 2>/dev/null)"; tree=
case "$mode" in
  tree) opt=--untracked
    changed() { git -c core.quotePath=false status --porcelain --no-renames --untracked-files=all; } ;;
  base) opt=; tree=HEAD; old="$(git merge-base "${2:-}" HEAD)" || { echo "Doc check: no merge base with '${2:-}'" >&2; exit 1; }
    changed() { git -c core.quotePath=false diff --name-status --no-renames "$old" HEAD; } ;;
  # Every file, as "<tag> <path>". A file missing from the working tree has a second line, tagged R.
  audit) opt=--untracked; old=
    changed() { git -c core.quotePath=false ls-files -t --cached --others --deleted --exclude-standard; } ;;
  *) opt=--cached
    changed() { git -c core.quotePath=false diff --cached --name-status --no-renames; } ;;
esac

# git grep exits 1 when nothing matches, which is not a failure. The options override
# personal git settings that add colors, line numbers or columns to the output.
search() { git -c core.quotePath=false grep --no-color --no-line-number --no-column "$@" || [ $? = 1 ]; }

errors="$({
  echo "@@changed" && changed &&
  # Every line of every doc, as "path:line", in its new and its old version.
  echo "@@new" && search $opt -e '^' $tree -- docs &&
  echo "@@old" && { [ -z "$old" ] || search -e '^' "$old" -- docs; }
} | awk -v mode="$mode" -v old="$old" -v tree="$tree" '
function trim(x) { sub(/^[ \t]+/, "", x); sub(/[ \t]+$/, "", x); return x }
# True when path p names file f, names a directory above it, or matches it with * wildcards.
function owns(p, f) {
  sub(/\/$/, "", p)
  # Without a wildcard, comparing strings is much faster than building a regular expression.
  if (!index(p, "*")) return f == p || index(f, p "/") == 1
  gsub(/[][\\.^$+?(){}|]/, "\\\\&", p); gsub(/\*/, ".*", p)
  return f ~ ("^" p "(/.*)?$")
}
function err(m) { if (!(m in said)) { said[m] = 1; print m } }

BEGIN { pre["new"] = tree; pre["old"] = old }
{ sub(/\r$/, "") }
/^@@/ { part = substr($0, 3); doc = ""; next }
# git grep on a commit prefixes each line with "commit:".
pre[part] != "" && index($0, pre[part] ":") == 1 { $0 = substr($0, length(pre[part]) + 2) }

part == "changed" {
  if (mode == "tree") { st = substr($0, 1, 2); f = substr($0, 4) }
  else { st = substr($0, 1, 1); f = substr($0, 3) }
  gsub(/^"|"$/, "", f)
  if (mode == "audit" && st == "R") gone[f] = 1
  else { changed[++nc] = f; deleted[f] = (st ~ /D/) }
  next
}

# A doc line, new or old.
{
  line = $0
  i = index(line, ":"); s = substr(line, 1, i - 1); line = substr(line, i + 1)
  if (s !~ /\.md$/ || s ~ /\/TEMPLATE\.md$/) next
  if (s != doc) { doc = s; sec = "" }
  if (line ~ /^## /) sec = trim(substr(line, 4))

  # Whitespace is dropped, so an edit that changes only whitespace does not count.
  text = line; gsub(/[ \t]+/, "", text); if (text != "") body[part, s] = body[part, s] text "\n"

  # Paths removed from a doc in this change still count, so a deleted file
  # resolves to the doc that described it.
  if (sec == "Location" && line ~ /^- *`[^`]*`/) {
    p = line; sub(/^- *`/, "", p); sub(/`.*/, "", p)
    own[++no] = p; owndoc[no] = s; ownpart[no] = part
  }
  # Source paths removed in this change still count, so that removing a path does
  # not turn off the check for the same change.
  if (s == "docs/environment.md" && sec == "Source" && line ~ /^- *`[^`]*`/) {
    p = line; sub(/^- *`/, "", p); sub(/`.*/, "", p)
    src[++ns] = p
  }
  if (part != "new") next

  if (mode == "audit") {
    rest = line
    while (match(rest, /(docs|\.\.)\/contracts\/[A-Za-z0-9_.*\/-]+/)) {
      p = substr(rest, RSTART, RLENGTH); rest = substr(rest, RSTART + RLENGTH)
      sub(/^\.\./, "docs", p); sub(/[.\/]+$/, "", p)
      ref[++nf] = p; refdoc[nf] = s
    }
  }

  if (s ~ /^docs\/business\//) {
    if (!(s in prefix) && line ~ /^ID prefix: *`[A-Z][A-Z0-9]*`/) {
      p = line; sub(/^ID prefix: *`/, "", p); sub(/`.*/, "", p)
      prefix[s] = p
    }
    if (sec == "Rules") {
      n = split(line, c, "|"); id = trim(c[2])
      if (!(s in prefix)) {
        if (n > 2 && id !~ /^(ID|:?-+:?)?$/) err("  " s ": has rules and no line above them of the form ID prefix: `ABC`")
      } else if (n > 2 && id ~ ("^" prefix[s] "-[0-9]+$")) { rules[++nr] = id; defined[id] = 1 }
    }
  }
  if (s ~ /^docs\/technical\// && line ~ /^Implements:/)
    while (match(line, /[A-Z][A-Z0-9]*-[0-9]+/)) {
      id = substr(line, RSTART, RLENGTH); line = substr(line, RSTART + RLENGTH)
      impl[id] = 1; cites[++nm] = id; citedoc[nm] = s
    }
}

END {
  for (k = 1; k <= nc; k++) {
    f = changed[k]
    if (f in gone) continue
    if (f ~ /^docs\/contracts\//) contract[f] = 1
    # Agent instructions and tooling carry no software behavior.
    if (f ~ /^(docs|\.githooks|\.claude|\.codex|\.agents|\.github)\//) continue
    if (f ~ /^(AGENTS\.md|CLAUDE\.md|README\.md|\.gitignore|\.gitattributes)$/) continue
    found = 0; tech = 0; code = 0; ok = 0; why = ""; nt = 0; techs = ""
    for (j = 1; j <= no; j++) {
      s = owndoc[j]
      # A path that a doc no longer lists counts only for a deleted file.
      if (!owns(own[j], f) || (ownpart[j] == "old" && !deleted[f])) continue
      found = 1; if (s ~ /^docs\/technical\//) tech = 1
      if (s == "docs/environment.md" || ((f, s) in tried)) continue
      tried[f, s] = 1; code = 1
      if (s ~ /^docs\/technical\//) { nt++; techs = techs (nt > 1 ? ", " : "") s }
      # A doc deleted together with the file it described also counts as changed.
      if (body["new", s] != body["old", s]) ok = 1
      else why = why "\n      " s " has no text change"
    }
    if (!found) err("  " f ": no doc lists this path in its Location section")
    else if (mode == "audit") { if (nt > 1) err("  " f ": several technical docs list it: " techs) }
    else if (code && !ok) err("  " f ": owning doc not updated" why)
    if (!found || tech || deleted[f]) continue
    if (!ns) err("  docs/environment.md: its Source section lists no path, so the check cannot tell source files from project files")
    for (j = 1; j <= ns; j++)
      if (owns(src[j], f)) { err("  " f ": is under the Source path " src[j] ", and no technical doc lists it"); break }
  }

  for (k = 1; k <= nr; k++) {
    id = rules[k]
    if (!(id in impl)) err("  " id ": no technical doc lists this rule on its Implements line")
  }
  for (k = 1; k <= nm; k++)
    if (!(cites[k] in defined))
      err("  " citedoc[k] ": Implements cites " cites[k] ", which no business doc defines")

  for (k = 1; k <= nf; k++) {
    found = 0
    for (f in contract) if (owns(ref[k], f)) { found = 1; break }
    if (!found) err("  " refdoc[k] ": names " ref[k] ", which does not exist")
  }
}')" || { echo "Doc check could not run: a git or awk command failed, so nothing was checked." >&2; exit 1; }

if [ "$mode" = audit ]; then
  [ -z "$errors" ] || printf 'Doc audit, advisory:\n%s\n' "$errors"
  exit 0
fi
if [ -n "$errors" ]; then
  {
    echo "Doc check failed:"
    echo "$errors"
    echo "Fix: list each path in the Location section of the doc that describes it, and update that"
    echo "doc to state the current behavior. List source files in a doc under docs/technical/, and"
    echo "source folders in the Source section of docs/environment.md. Every rule ID needs a"
    echo "technical doc that implements it. If no doc statement can change, do not make a filler"
    echo "edit: tell the user, who decides whether to skip the check. Rules: AGENTS.md."
  } >&2
  exit 1
fi
exit 0
