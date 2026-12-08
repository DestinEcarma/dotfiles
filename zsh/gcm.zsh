# gcm: AI-generated Conventional Commit messages (zsh + gemini CLI)
#
# Usage: gcm [diff|compact|summary] [-m MODEL] [-g GUIDE]
# Env:   GCM_MODEL (default model), GCM_MAX_CHARS (diff truncation limit)

# Y/n prompt; Enter counts as yes
_gcm_yes() {
    local k
    read -rk 1 "k?$1 [Y/n] "
    print >&2
    [[ $k == [Yy$'\n'] ]]
}

# Braille spinner on stderr while background PID runs; returns PID's exit status
_gcm_spin() {
    local pid=$1 label=$2 i=1
    local -a frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
    if [[ ! -t 2 ]]; then
        wait $pid
        return
    fi
    printf '\e[?25l' >&2 # hide cursor
    while kill -0 $pid 2>/dev/null; do
        printf '\r%s %s' "${frames[i]}" "$label" >&2
        ((i = i % ${#frames} + 1))
        sleep 0.1
    done
    printf '\r\e[K\e[?25h' >&2 # clear line, show cursor
    wait $pid
}

# Generate message into $1 from diff in $2 using prompt $3 and model $4
_gcm_generate() {
    local out=$1 input=$2 prompt=$3 model=$4
    local err pid rc
    local -a tmo=()
    err="$(mktemp -t gcm.err.XXXXXX)"

    if (( $+commands[timeout] )); then
        tmo=(timeout 45)
    elif (( $+commands[gtimeout] )); then
        tmo=(gtimeout 45) # macOS: brew install coreutils
    fi

    "${tmo[@]}" gemini --model "$model" --prompt "$prompt" <<<"$input" >"$out" 2>"$err" &
    pid=$!
    trap 'kill $pid 2>/dev/null; printf "\r\e[K\e[?25h" >&2; rm -f "$err"; return 130' INT TERM

    _gcm_spin $pid "Generating commit message with $model..."
    rc=$?
    trap - INT TERM

    if ((rc != 0)); then
        printf 'Generation failed (exit %d).\n' $rc >&2
        [[ -s $err ]] && sed 's/^/  /' "$err" >&2
        rm -f "$err"
        return 1
    fi
    rm -f "$err"

    # Normalize: drop code fences, force "-" bullets, trim trailing blank lines
    print -r -- "$(grep -v '^[[:space:]]*```' "$out" | sed 's/^\([[:space:]]*\)[*•] /\1- /')" >"$out"
    [[ -s $out ]] || { printf 'Model returned an empty message.\n' >&2; return 1 }
}

gcm() {
    emulate -L zsh
    setopt local_options local_traps no_monitor no_notify

    local mode=diff
    local model=${GCM_MODEL:-gemini-3.5-flash-lite}
    local guide=""
    local max_chars=${GCM_MAX_CHARS:-60000}
    local usage='Usage: gcm [diff|compact|summary] [-m MODEL] [-g GUIDE]'
    local input prompt tmp key editor

    while (($# > 0)); do
        case "$1" in
        diff | compact | summary) mode=$1; shift ;;
        min) mode=compact; shift ;;
        stat) mode=summary; shift ;;
        -m | --model)
            (($# >= 2)) || { print -u2 "$usage"; return 1 }
            model=$2; shift 2 ;;
        -g | --guide)
            (($# >= 2)) || { print -u2 "$usage"; return 1 }
            guide=$2; shift 2 ;;
        -h | --help) print "$usage"; return 0 ;;
        *) print -u2 "$usage"; return 1 ;;
        esac
    done

    # Preflight
    git rev-parse --is-inside-work-tree &>/dev/null || { print -u2 'Not inside a git repository.'; return 1 }
    (( $+commands[gemini] )) || { print -u2 'gemini CLI not found in PATH.'; return 1 }

    # Skip noisy generated files that waste tokens
    local -a excludes=(
        # Lockfiles
        ':!package-lock.json' ':!pnpm-lock.yaml' ':!yarn.lock' ':!*lock' ':!*.lock' ':!go.sum'
        # Binary and large assets
        ':!*.png' ':!*.jpg' ':!*.jpeg' ':!*.gif' ':!*.webp' ':!*.pdf'
    )

    case "$mode" in
        diff)    input="$(git diff --cached -- $excludes)" ;;
        compact) input="$(git diff --cached -U0 -w --ignore-blank-lines -- $excludes)" ;;
        summary) input="$(git diff --cached --stat --summary)" ;;
    esac


    [[ -z $input ]] && { print 'No staged changes found.'; return 1 }

    if ((${#input} > max_chars)); then
        input="${input[1,max_chars]}"$'\n[diff truncated]'
        print -u2 "Note: diff truncated to $max_chars chars (try 'gcm compact' or 'gcm summary')."
    fi

    prompt="Write a Conventional Commit message using this format:

<type>: <summary>

<body>

Rules:
- Choose the best type from: feat, fix, docs, style, refactor, perf, test, chore, ci, build, revert.
- Use feat for new features and fix for bug fixes; use the others only when clearly appropriate.
- If none of these fit, create a short custom type that matches the commit content.
- The summary must be a single concise line (preferably under ~70 characters), imperative mood, no trailing period.
- The body should be short but informative, focusing on what changed and why. Always use bullet points starting with a dash (-), never an asterisk (*).
- Do not include file paths, diffs, code fences, or surrounding UI/output.
- Output only the commit message, with no extra commentary."
    [[ -n $guide ]] && prompt+=$'\n\nHere is a guide for this commit:\n'"$guide"

    tmp="$(mktemp -t gcm.XXXXXX)"
    trap 'rm -f "$tmp"; printf "\e[?25h" >&2' EXIT

    _gcm_generate "$tmp" "$input" "$prompt" "$model" || return 1

    editor=${VISUAL:-${EDITOR:-vi}}

    while true; do
        cat "$tmp"

        read -rk 1 "key?Commit? [Y]es / [e]dit / [r]egenerate / [n]o: "
        print
        case "$key" in
        [Yy] | $'\n')
            [[ -s $tmp ]] || { print -u2 'Message is empty; aborting.'; return 1 }
            git commit -F "$tmp" || return 1
            break ;;
        [Ee]) ${=editor} "$tmp" ;;
        [Rr]) _gcm_generate "$tmp" "$input" "$prompt" "$model" || return 1 ;;
        *) print 'Aborted.'; return 0 ;;
        esac
    done

    if _gcm_yes 'Push this commit?'; then
        if git rev-parse --abbrev-ref --symbolic-full-name '@{u}' &>/dev/null; then
            git push
        else
            git push -u origin HEAD # first push of a new branch
        fi
    fi
}
