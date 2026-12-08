# Session reader for session-browser, sourced by bin/session-browser.
# Interface (other readers define the same names):
#   agent_name, browser_title, default_projects_directory
#   load_sessions                 fill the session_* and project_* arrays
#   project_folder_for DIR        print the project folder for DIR
#   read_session_title FILE       print the session title, or nothing
#   read_project_directory FILE   print the session's directory
#   read_latest_messages FILE N   print the last N messages
# The readers need jq, so session-browser skips them without it.

agent_name="Claude Code"
browser_title="Claude Sessions"
default_projects_directory=${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects

# Load every session, skipping subagent transcripts.
load_sessions() {
  local file folder project stamp

  # Glob plain files, newest first, without erroring when none match.
  for file in $projects_directory/*/*.jsonl(N.om); do
    folder=${file:h:t}
    project=${project_for_folder[$folder]:-0}
    if (( project == 0 )); then
      project_folders+=($folder)
      project=${#project_folders}
      project_for_folder[$folder]=$project
      # Record the first file seen, which is the project's newest.
      project_newest_session+=($(( ${#session_files} + 1 )))
      project_session_counts+=(0)
    fi
    (( project_session_counts[project]++ ))

    zstat -A stamp +mtime $file
    session_files+=($file)
    session_ids+=(${${file:t:r}//[[:cntrl:]]/ })
    session_projects+=($project)
    session_times+=($stamp[1])
  done
  session_count=${#session_files}
}

# Replace non-alphanumerics with dashes, as handoff's project_directory_for does.
project_folder_for() {
  print -r -- ${1//[^a-zA-Z0-9]/-}
}

# Print the latest AI-generated title.
read_ai_title() {
  local line=$(grep -E '"type": ?"ai-title"' $1 | tail -n 1)
  [[ -n $line ]] || return 0
  print -r -- $line | jq -r '.aiTitle // empty' 2>/dev/null
}

# Print the first typed prompt, skipping tool results.
read_first_prompt() {
  grep -E '"kind": ?"human"' $1 | head -n 20 |
    jq -r 'select((.message.content | type) == "string") | .message.content' \
      2>/dev/null |
    head -n 1
}

# Prefer the AI title and fall back to the first prompt.
read_session_title() {
  local title=$(read_ai_title $1)
  [[ -n $title ]] || title=$(read_first_prompt $1)
  print -r -- $title
}

# Read the first "cwd", since the folder name is not reversible.
read_project_directory() {
  local line dir
  line=$(grep -m 1 -o -E '"cwd": ?"[^"]*"' $1)
  dir=${line#*:}
  dir=${${dir# }#\"}
  dir=${dir%\"}
  print -r -- $dir
}

# Print "you:" and "ai:" lines on one line each, parsing each entry alone.
read_latest_messages() {
  jq -rR '
    def flat: gsub("\\s+"; " ");
    fromjson? | (select(.type == "user" and .origin.kind == "human"
                        and ((.message.content | type) == "string"))
                  | "you: " + (.message.content | flat)),
                (select(.type == "assistant")
                  | .message.content[]? | select(.type == "text")
                  | "ai: " + (.text | flat))
  ' $1 2>/dev/null | tail -n $2
}
