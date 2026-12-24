#!/usr/bin/env zsh

# ============================================================
# THE WEB MACHINE X
# ZSH SYSTEM MODULE
# Developer: Exanumetric
# ============================================================

emulate -LR zsh
setopt NO_UNSET

# ------------------------------------------------------------
# 1. PROJECT CONFIGURATION
# ------------------------------------------------------------

readonly PROJECT="The Web Machine X"
readonly VERSION="v0.4"
readonly DEVELOPER="Exanumetric"

typeset -a LANGUAGES=(
    HTML CSS JavaScript TypeScript
    BASIC Perl OCaml Racket
    Haxe EJS Zsh D Crystal Clojure
)

# ------------------------------------------------------------
# 2. HEADER
# ------------------------------------------------------------

print_header() {
    clear

    print "========================================"
    print "         $PROJECT"
    print "         ZSH SYSTEM MODULE"
    print "========================================"
    print "Version: $VERSION"
    print "Developer: $DEVELOPER"
    print "========================================"
}

# ------------------------------------------------------------
# 3. SYSTEM INFORMATION
# ------------------------------------------------------------

system_information() {
    print_header

    print "\nSYSTEM INFORMATION"
    print "Operating system: $(uname -s)"
    print "Kernel: $(uname -r)"
    print "Architecture: $(uname -m)"
    print "Shell: $ZSH_VERSION"
    print "User: $USER"
    print "Home: $HOME"
    print "Current directory: $PWD"

    read "REPLY?Press ENTER to continue..."
}

# ------------------------------------------------------------
# 4. LANGUAGE REGISTRY
# ------------------------------------------------------------

language_registry() {
    print_header

    print "\nLANGUAGE REGISTRY"

    local index=1

    for language in "${LANGUAGES[@]}"; do
        printf "%2d. %s\n" "$index" "$language"
        (( index++ ))
    done

    print "\nTotal registered entries: ${#LANGUAGES[@]}"

    read "REPLY?Press ENTER to continue..."
}

# ------------------------------------------------------------
# 5. BINARY CONVERSION
# ------------------------------------------------------------

to_binary() {
    local number=$1
    local result=""

    if (( number == 0 )); then
        print "0"
        return
    fi

    while (( number > 0 )); do
        result="$(( number % 2 ))$result"
        (( number /= 2 ))
    done

    print "$result"
}

# ------------------------------------------------------------
# 6. HEXADECIMAL CONVERSION
# ------------------------------------------------------------

to_hexadecimal() {
    printf "%X\n" "$1"
}

# ------------------------------------------------------------
# 7. ENCAPSULATION-STYLE FUNCTION
# ------------------------------------------------------------

registry_count() {
    print "${#LANGUAGES[@]}"
}

# ------------------------------------------------------------
# 8. POLYMORPHISM-STYLE DISPATCH
# ------------------------------------------------------------

execute_component() {
    local component=$1

    case "$component" in
        core)
            print "WMX Core initialized."
            ;;
        memory)
            print "WMX Memory subsystem initialized."
            ;;
        network)
            print "WMX Network subsystem initialized."
            ;;
        *)
            print "Unknown component."
            ;;
    esac
}

# ------------------------------------------------------------
# 9. FILE INFORMATION
# ------------------------------------------------------------

file_information() {
    print_header

    print "\nFILE INFORMATION"

    print "Current directory: $PWD"
    print "Directory entries:"

    ls -la

    read "REPLY?Press ENTER to continue..."
}

# ------------------------------------------------------------
# 10. LINEAR SEARCH O(n)
# ------------------------------------------------------------

linear_search() {
    local target=$1
    shift

    local index=0
    local value

    for value in "$@"; do
        if [[ "$value" == "$target" ]]; then
            print "$index"
            return 0
        fi

        (( index++ ))
    done

    print "-1"
    return 1
}

# ------------------------------------------------------------
# 11. BINARY SEARCH O(log n)
# ------------------------------------------------------------

binary_search() {
    local target=$1
    shift

    local -a values=("$@")

    local low=1
    local high=${#values[@]}

    while (( low <= high )); do
        local middle=$(( (low + high) / 2 ))
        local value=${values[$middle]}

        if (( value == target )); then
            print $(( middle - 1 ))
            return 0
        elif (( value < target )); then
            (( low = middle + 1 ))
        else
            (( high = middle - 1 ))
        fi
    done

    print "-1"
    return 1
}

# ------------------------------------------------------------
# 12. MAIN MENU
# ------------------------------------------------------------

main_menu() {
    while true; do
        print_header

        print "\nMAIN MENU"
        print "1. System Information"
        print "2. Language Registry"
        print "3. Binary Conversion"
        print "4. Hexadecimal Conversion"
        print "5. Component Execution"
        print "6. File Information"
        print "7. Algorithm Demonstration"
        print "8. Exit"

        read "choice?Select an option: "

        case "$choice" in
            1)
                system_information
                ;;
            2)
                language_registry
                ;;
            3)
                read "number?Enter decimal number: "
                print "Binary: $(to_binary "$number")"
                read "REPLY?Press ENTER..."
                ;;
            4)
                read "number?Enter decimal number: "
                print "Hexadecimal: $(to_hexadecimal "$number")"
                read "REPLY?Press ENTER..."
                ;;
            5)
                read "component?Component (core/memory/network): "
                execute_component "$component"
                read "REPLY?Press ENTER..."
                ;;
            6)
                file_information
                ;;
            7)
                local -a values=(10 20 30 40 50 60 70 80)

                print "Linear search for 60:"
                linear_search 60 "${values[@]}"

                print "Binary search for 60:"
                binary_search 60 "${values[@]}"

                print "Linear search: O(n)"
                print "Binary search: O(log n)"

                read "REPLY?Press ENTER..."
                ;;
            8)
                break
                ;;
            *)
                print "Invalid selection."
                sleep 1
                ;;
        esac
    done
}

# ------------------------------------------------------------
# 13. INITIALIZATION
# ------------------------------------------------------------

print_header

print "Initializing WMX Zsh module..."
print "Checking shell environment..."
print "Loading language registry..."
print "Initialization complete."

sleep 1

main_menu

print_header
print "WMX ZSH MODULE SHUTDOWN"
