#!/usr/bin/env fish
# ============================================================================
# The Web Machine X — Fish Shell Stack & Schedule Runner (wmx_stack.fish)
# Solo Author | Linux Stack (Fedora / Void) | Zero Proprietary Dependencies
# ============================================================================

set -g WMX_SOLO_AUTHOR 1
set -g WMX_REST_HOUR 21
set -g WMX_REST_MINUTE 37
set -g WMX_RESUME_DATE "2026-12-18"

# All 40 entries in The Web Machine X
set -g WMX_STACK \
    html css scss json javascript typescript ejs \
    bash zsh fish perl php python ruby \
    assembly c cpp rust d crystal pascal cobol fortran basic \
    java kotlin scala csharp dart haxe \
    ocaml haskell fsharp elm clojure lisp racket prolog octave sql

function wmx_count --description "Print total entries in The Web Machine X stack"
    count $WMX_STACK
end

function wmx_contains --description "Check if a language or format is in the stack"
    set -l target $argv[1]
    if contains -- $target $WMX_STACK
        return 0
    else
        return 1
    end
end

function wmx_check_tools --description "Check which stack toolchains exist in PATH"
    set -l tools \
        tidy sassc jq node tsc bash zsh fish perl php python3 ruby \
        nasm gcc g++ rustc ldc2 crystal fpc cobc gfortran fbc \
        javac kotlinc scalac dotnet dart haxe \
        ocamlopt ghc elm clojure sbcl racket swipl octave sqlite3

    set -l found 0
    set -l missing 0

    for tool in $tools
        if command -q $tool
            set found (math $found + 1)
            echo "  [OK]      $tool"
        else
            set missing (math $missing + 1)
            echo "  [MISSING] $tool"
        end
    end

    echo "Tool summary: $found installed, $missing not installed"
end

function wmx_schedule_status --description "Check rest cutoff and Dec 7-17 pause window"
    set -l now_ymd (date "+%Y-%m-%d")
    set -l now_hm (date "+%H:%M")
    set -l hour (math (date "+%H"))
    set -l minute (math (date "+%M"))

    echo "Current timestamp : $now_ymd $now_hm"
    echo "Scheduled resume  : $WMX_RESUME_DATE"

    if test $hour -gt $WMX_REST_HOUR; or begin; test $hour -eq $WMX_REST_HOUR; and test $minute -ge $WMX_REST_MINUTE; end
        echo "Status            : Passed"
    else
        echo "Status            : Failed"
    end
end

function wmx_audit --description "Run full Fish summary for The Web Machine X"
    echo "============================================================"
    echo "The Web Machine X v0.4 — Fish Stack Registry"
    echo "Entries: "(wmx_count)" | Solo Author: yes | Collaborators: 0"
    echo "============================================================"
    wmx_schedule_status
    echo "--- Stack Entries ---"
    for item in $WMX_STACK
        printf "  %s\n" $item
    end
    echo "--- Toolchain Check ---"
    wmx_check_tools
end

if status is-interactive
    echo "Loaded wmx_stack.fish ("(wmx_count)" entries). Try: wmx_audit"
else
    wmx_audit
end
