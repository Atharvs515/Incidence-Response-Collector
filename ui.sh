#!/bin/bash
# Terminal UI for the Incident Evidence Collector (works with macOS Bash 3.2)

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
EVIDENCE_ROOT="$PROJECT_DIR/evidence"

for m in command_logger system_info process_info network_info filesystem_info manifest; do
    source "$PROJECT_DIR/modules/$m.sh" || exit 1
done

NAMES=("System information" "Running processes" "Network interfaces" "Mounted filesystems")
FUNCS=(collect_system_info collect_process_info collect_network_info collect_filesystem_info)
FILES=(system_info.txt process_info.txt network_info.txt filesystem_info.txt)
PICK=(1 1 1 1)

B=$'\e[1m'; R=$'\e[7m'; G=$'\e[1;32m'; Y=$'\e[1;33m'; E=$'\e[1;31m'
C=$'\e[1;36m'; M=$'\e[1;35m'; U=$'\e[1;34m'; N=$'\e[0m'

restore() { printf '\e[?25h\e[?1049l'; }

size() {
    ROWS=24; COLS=80
    local r c
    read -r r c < <(stty size 2>/dev/null </dev/tty)
    [ "${r:-0}" -gt 0 ] && ROWS=$r
    [ "${c:-0}" -gt 0 ] && COLS=$c
    PAD=$(( (COLS - 60) / 2 )); [ "$PAD" -lt 0 ] && PAD=0
    PAD=$(printf '%*s' "$PAD" '')
}

# center COLOR TEXT
center() {
    local p=$(( (COLS - ${#2}) / 2 ))
    [ "$p" -lt 0 ] && p=0
    printf '%*s%s%s%s\n' "$p" '' "$1" "$2" "$N"
}

glyph() {
    case "$1" in
        I) g=("#####" "  #  " "  #  " "  #  " "#####") ;;
        N) g=("#   #" "##  #" "# # #" "#  ##" "#   #") ;;
        C) g=(" ####" "#    " "#    " "#    " " ####") ;;
        D) g=("#### " "#   #" "#   #" "#   #" "#### ") ;;
        E) g=("#####" "#    " "#### " "#    " "#####") ;;
        T) g=("#####" "  #  " "  #  " "  #  " "  #  ") ;;
        V) g=("#   #" "#   #" "#   #" " # # " "  #  ") ;;
        O) g=(" ### " "#   #" "#   #" "#   #" " ### ") ;;
        L) g=("#    " "#    " "#    " "#    " "#####") ;;
        R) g=("#### " "#   #" "#### " "#  # " "#   #") ;;
    esac
}

# big COLOR WORD SCALE
big() {
    local row i j line ch out
    for row in 0 1 2 3 4; do
        line=""
        for ((i = 0; i < ${#2}; i++)); do
            glyph "${2:$i:1}"
            line="$line${g[$row]} "
        done
        line="${line% }"
        out=""
        for ((j = 0; j < ${#line}; j++)); do
            ch="${line:$j:1}"
            out="$out$ch"
            [ "$3" -eq 2 ] && out="$out$ch"
        done
        center "$1" "${out//\#/█}"
    done
}

# header "title" [big]  -> HEAD = number of lines used
header() {
    size
    printf '\e[H\e[2J'
    if [ "$2" = big ] && [ "$COLS" -ge 56 ] && [ "$ROWS" -ge 23 ]; then
        local scale=1 gap=0 top
        [ "$COLS" -ge 112 ] && scale=2
        [ "$ROWS" -ge 28 ] && gap=1
        top=$(( (ROWS - 23) / 2 )); [ "$top" -lt 0 ] && top=0
        for ((; top > 0; top--)); do echo; done
        big "$C" INCIDENT "$scale"; [ "$gap" -eq 1 ] && echo
        big "$M" EVIDENCE "$scale"; [ "$gap" -eq 1 ] && echo
        big "$Y" COLLECTOR "$scale"
        center "$G" "$1"
        HEAD=18
    else
        center "$C" "======================================"
        center "$M" "I N C I D E N T   E V I D E N C E"
        center "$Y" "C O L L E C T O R"
        center "$C" "======================================"
        center "$G" "$1"
        echo
        HEAD=6
    fi
}

# draw SELECTED TOP ROWS item...
draw() {
    local cur=$1 top=$2 rows=$3 i text
    shift 3
    local list=("$@")
    for ((i = top; i < ${#list[@]} && i < top + rows; i++)); do
        text=$(printf '  %-34s  ' "${list[$i]}")
        if [ "$i" -eq "$cur" ]; then center "$R$C" "$text"; else center "$B" "$text"; fi
    done
}

show_guide() {
    cat <<GUIDE
${C}WHAT THIS TOOL DOES${N}
Takes a timestamped snapshot of a computer for incident response
and records SHA-256 hashes so later changes can be detected.

${M}WHAT IT CAN DO${N}
  * System info: date, hostname, user, uptime, logins, OS, kernel
  * Processes: IDs, owner, CPU, memory, running time, name
  * Network: interface details
  * Filesystems: disk usage and mounts
  * Browse past reports and verify them against the manifest

${Y}COMMANDS${N} (run inside the project folder)
  ${G}bash ui.sh${N}                    Open the menu interface
  ${G}bash ui.sh guide${N}              Show this guide
  ${G}bash incident_collector.sh${N}    Collect everything, no menu
  ${G}chmod +x ui.sh${N}                Then you can start it with ./ui.sh
  ${G}ls evidence${N}                   List saved collections

${U}MENU OPTIONS${N}
  New collection       Tick the modules you want, then start
  Browse and verify    Open a report or check integrity
  Guide                Show this page
  Quit                 Leave the program

${C}KEYS${N}
  Up/Down or k/j  move      Enter  select
  Space           tick      q      go back / close a page

Only use on systems you own or have permission to inspect.
GUIDE
}

view_guide() {
    printf '\e[?25h'
    if command -v less >/dev/null 2>&1; then show_guide | LESS= less -R
    else header "Guide"; show_guide; pause; fi
    printf '\e[?1049h\e[?25l'
}

read_key() {
    local k rest
    IFS= read -rsn1 k || { KEY=quit; return; }
    case "$k" in
        $'\e') rest=""; IFS= read -rsn2 -t 1 rest
               case "$rest" in "[A") KEY=up ;; "[B") KEY=down ;; *) KEY=back ;; esac ;;
        k) KEY=up ;;
        j) KEY=down ;;
        q) KEY=back ;;
        " ") KEY=space ;;
        "") KEY=enter ;;
        *) KEY=other ;;
    esac
}

pause() { echo; center "$U" "Press any key to continue..."; read_key; }

# menu "title" item...  -> sets CHOICE (index). Returns 1 on back.
menu() {
    local title="$1" i cur=0 top=0 rows n
    shift
    local items=("$@")
    n=${#items[@]}
    while true; do
        header "$title" "$STYLE"
        rows=$(( ROWS - HEAD - 2 ))
        [ "$rows" -lt 3 ] && rows=3
        [ "$cur" -lt "$top" ] && top=$cur
        [ "$cur" -ge $((top + rows)) ] && top=$((cur - rows + 1))
        draw "$cur" "$top" "$rows" "${items[@]}"
        center "$U" "Up/Down move   Enter select   q back"
        read_key
        case "$KEY" in
            up) cur=$(( (cur + n - 1) % n )) ;;
            down) cur=$(( (cur + 1) % n )) ;;
            enter) CHOICE=$cur; return 0 ;;
            back) return 1 ;;
            quit) exit 0 ;;
        esac
    done
}

run_collection() {
    local i dir base warn any=0
    for i in 0 1 2 3; do [ "${PICK[$i]}" -eq 1 ] && any=1; done
    header "Collecting evidence"
    if [ "$any" -eq 0 ]; then echo "${Y}Select at least one module first.${N}"; pause; return; fi

    base="$EVIDENCE_ROOT/collection_$(date +%Y%m%d_%H%M%S)"
    dir="$base"
    i=1
    while [ -e "$dir" ]; do dir="${base}_$i"; i=$((i + 1)); done
    mkdir -p "$dir" || { echo "${E}Cannot create $dir${N}"; pause; return; }

    for i in 0 1 2 3; do
        [ "${PICK[$i]}" -eq 1 ] || continue
        printf '%s  %-24s running...' "$PAD" "${NAMES[$i]}"
        "${FUNCS[$i]}" "$dir/${FILES[$i]}" </dev/null >/dev/null 2>&1
        warn=$(grep -cE '^(Exit Status: [1-9]|ERROR:)' "$dir/${FILES[$i]}")
        if [ ! -s "$dir/${FILES[$i]}" ]; then
            printf '\r%s  %-24s %s\e[K\n' "$PAD" "${NAMES[$i]}" "${E}FAILED${N}"
        elif [ "$warn" -gt 0 ]; then
            printf '\r%s  %-24s %s\e[K\n' "$PAD" "${NAMES[$i]}" "${Y}done, $warn warning(s)${N}"
        else
            printf '\r%s  %-24s %s\e[K\n' "$PAD" "${NAMES[$i]}" "${G}done${N}"
        fi
    done
    create_manifest "$dir"
    echo "$PAD  SHA-256 manifest         created"
    echo
    echo "$PAD  Saved to: $dir"
    pause
}

new_collection() {
    local i mark cur=0
    while true; do
        local items=()
        for i in 0 1 2 3; do
            mark=" "; [ "${PICK[$i]}" -eq 1 ] && mark="x"
            items[$i]="[$mark] ${NAMES[$i]}"
        done
        items[4]="Start collection"
        header "New collection"
        draw "$cur" 0 5 "${items[@]}"
        echo
        center "$U" "Up/Down move   Space/Enter toggle or start   q back"
        read_key
        case "$KEY" in
            up) cur=$(( (cur + 4) % 5 )) ;;
            down) cur=$(( (cur + 1) % 5 )) ;;
            space|enter)
                if [ "$cur" -eq 4 ]; then run_collection; return
                else PICK[$cur]=$(( 1 - PICK[cur] )); fi ;;
            back) return ;;
            quit) exit 0 ;;
        esac
    done
}

hash_of() {
    if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1"
    else sha256sum "$1"; fi 2>/dev/null | awk '{print $1}'
}

# Matches by file name, so it still works if the folder was moved or copied
verify() {
    local dir="$1" sum path name f bad=0 count=0
    header "Integrity check: $(basename "$dir")"
    if [ ! -f "$dir/manifest.txt" ]; then
        echo "${Y}No manifest, so this collection cannot be verified.${N}"; pause; return
    fi
    while read -r sum path; do
        [[ "$sum" =~ ^[0-9a-f]{64}$ ]] || continue
        name="${path##*/}"
        count=$((count + 1))
        if [ ! -f "$dir/$name" ]; then echo "$PAD  ${E}MISSING${N}   $name"; bad=1
        elif [ "$(hash_of "$dir/$name")" = "$sum" ]; then echo "$PAD  ${G}OK${N}        $name"
        else echo "$PAD  ${E}MODIFIED${N}  $name"; bad=1; fi
    done < "$dir/manifest.txt"
    for f in "$dir"/*.txt; do
        name="${f##*/}"
        [ "$name" = manifest.txt ] && continue
        grep -qE "^[0-9a-f]{64} .*/$name\$" "$dir/manifest.txt" || { echo "$PAD  ${Y}UNLISTED${N}  $name"; bad=1; }
    done
    echo
    if [ "$count" -eq 0 ]; then echo "${E}Manifest contains no hashes.${N}"
    elif [ "$bad" -eq 0 ]; then echo "${G}All files match the manifest.${N}"
    else echo "${E}Verification failed.${N}"; fi
    pause
}

browse() {
    local d dir f
    while true; do
        local dirs=() labels=()
        for d in "$EVIDENCE_ROOT"/collection_*/; do
            [ -d "$d" ] || continue
            d="${d%/}"
            dirs=("$d" "${dirs[@]}")
            labels=("$(basename "$d")" "${labels[@]}")
        done
        if [ ${#dirs[@]} -eq 0 ]; then header "Past collections"; echo "None yet."; pause; return; fi
        menu "Past collections (newest first)" "${labels[@]}" || return
        dir="${dirs[$CHOICE]}"
        while true; do
            local files=()
            for f in "$dir"/*.txt; do [ -f "$f" ] && files[${#files[@]}]="${f##*/}"; done
            menu "$(basename "$dir")" "Verify integrity" "${files[@]}" || break
            if [ "$CHOICE" -eq 0 ]; then verify "$dir"
            else
                f="$dir/${files[$((CHOICE - 1))]}"
                printf '\e[?25h'
                if command -v less >/dev/null 2>&1; then LESS= less -S "$f"
                else header "$f"; cat "$f"; pause; fi
                printf '\e[?1049h\e[?25l'
            fi
        done
    done
}

case "$1" in
    guide|help|--help|-h) show_guide; exit 0 ;;
    "") ;;
    *) echo "Unknown option: $1 (try: bash ui.sh guide)" >&2; exit 1 ;;
esac

if [ ! -t 0 ] || [ ! -t 1 ]; then echo "Run this in an interactive terminal." >&2; exit 1; fi

trap restore EXIT
trap 'exit 130' INT TERM
printf '\e[?1049h\e[?25l'

while true; do
    STYLE=big
    menu "Snapshot a system, then verify the evidence" "New collection" "Browse and verify evidence" "Guide" "Quit" || break
    STYLE=""
    case "$CHOICE" in
        0) new_collection ;;
        1) browse ;;
        2) view_guide ;;
        3) break ;;
    esac
done
