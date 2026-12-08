# Pi session reader for session-browser. It defines the interface listed in
# sessions/claude.zsh.
# Read branches in file order, so abandoned ones appear in previews.

agent_name="Pi"
browser_title="Pi Sessions"
default_projects_directory=$HOME/.pi/agent/sessions

# Load every session.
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
    # Take the id after the timestamp in <timestamp>_<session-id>.jsonl.
    session_ids+=(${${${file:t:r}#*_}//[[:cntrl:]]/ })
    session_projects+=($project)
    session_times+=($stamp[1])
  done
  session_count=${#session_files}
}

# Map /Users/you/my.app to --Users-you-my.app--.
project_folder_for() {
  local directory=${1#[/\\]}
  print -r -- "--${directory//[\/\\:]/-}--"
}

# Print the latest /name, or nothing when unset or cleared.
read_session_name() {
  local line=$(grep -E '"type": ?"session_info"' $1 | tail -n 1)
  [[ -n $line ]] || return 0
  print -r -- $line | jq -r '.name // empty' 2>/dev/null
}

# Print the first typed prompt, joining text blocks.
read_first_prompt() {
  grep -E '"role": ?"user"' $1 | head -n 20 |
    jq -r 'select(.type == "message" and .message.role == "user")
           | .message.content
           | if type == "string" then .
             else [.[]? | select(.type == "text") | .text] | join(" ") end
           | gsub("\\s+"; " ") | select(length > 0)' 2>/dev/null |
    head -n 1
}

# Prefer the session name and fall back to the first prompt.
read_session_title() {
  local title=$(read_session_name $1)
  [[ -n $title ]] || title=$(read_first_prompt $1)
  print -r -- $title
}

# Read the "cwd" from the header, since the folder name is not reversible.
read_project_directory() {
  local line dir
  line=$(head -n 1 $1 | grep -o -E '"cwd": ?"[^"]*"')
  dir=${line#*:}
  dir=${${dir# }#\"}
  dir=${dir%\"}
  print -r -- $dir
}

# Print "you:" and "ai:" lines on one line each, parsing each entry alone.
read_latest_messages() {
  jq -rR '
    def flat: gsub("\\s+"; " ");
    def blocks: [.[]? | select(.type == "text") | .text] | join(" ");
    fromjson? | select(.type == "message") | .message
    | ((select(.role == "user")
        | (.content | if type == "string" then . else blocks end)
        | select(length > 0) | "you: " + flat),
       (select(.role == "assistant")
        | .content[]? | select(.type == "text") | "ai: " + (.text | flat)))
  ' $1 2>/dev/null | tail -n $2
}
