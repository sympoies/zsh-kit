#!/usr/bin/env -S zsh -f

setopt pipe_fail err_exit nounset

typeset -gr WRAPPER="${0:A:h:h}/bin/agy-prompt-segment"

fail() {
  emulate -L zsh
  print -u2 -r -- "FAIL: $*"
  exit 1
}

typeset tmp_dir=''
tmp_dir="$(mktemp -d 2>/dev/null || mktemp -d -t agy-prompt-segment-test.XXXXXX)"

{
  typeset local_bin="$tmp_dir/.local/nils-cli/bin"
  mkdir -p -- "$local_bin" "$tmp_dir/bin"
  ln -s -- "$commands[bash]" "$tmp_dir/bin/bash"
  typeset -a adapter=(env -i HOME="$tmp_dir" PATH="$tmp_dir/bin" "$WRAPPER")
  typeset output=''

  if output="$("${adapter[@]}" --is-enabled 2>&1)"; then
    fail "missing agy-cli should hide the segment"
  fi
  [[ -z "$output" ]] || fail "missing agy-cli should be quiet"

  cat > "$tmp_dir/bin/agy-cli" <<'STUB'
#!/usr/bin/env bash
[[ "$*" == "prompt-segment --is-enabled" ]] || exit 2
exit 7
STUB
  chmod +x "$tmp_dir/bin/agy-cli"
  typeset rc=0
  "${adapter[@]}" --is-enabled || rc=$?
  (( rc == 7 )) || fail "PATH check should preserve the CLI exit status"

  cat > "$local_bin/agy-cli" <<'STUB'
#!/usr/bin/env bash
[[ "$AGY_PROMPT_SEGMENT_ENABLED" == true && "$1" == prompt-segment ]] || exit 2
if [[ "$#" == 2 && "$2" == --is-enabled ]]; then
  exit 0
fi
[[ "$#" == 3 && "$2" == --time-format && "$3" == '%m-%d %H:%M' ]] || exit 2
[[ "$AGY_PROMPT_SEGMENT_ZSH_ESCAPE_ENABLED" == true ]] || exit 2
printf '%s\n' 'example 5h:80%% W:60%%'
STUB
  chmod +x "$local_bin/agy-cli"
  "${adapter[@]}" --is-enabled || fail "local agy-cli should take precedence"
  output="$("${adapter[@]}" --time-format '%m-%d %H:%M')" || fail "render failed"
  [[ "${(%)output}" == 'example 5h:80% W:60%' ]] || fail "incorrect quota in Zsh"
} always {
  command rm -rf -- "$tmp_dir"
}
