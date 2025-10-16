#!/bin/bash



RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
RESET='\033[0m'


add_users() {
    file=$1
    if [ ! -f "$file" ]; then
        echo -e "${RED}File not found!${RESET}"
        exit 1
    fi
    while read name; do
        [ -z "$name" ] && continue
        if id "$name" &>/dev/null; then
            echo -e "${RED}$name already exists${RESET}"
        else
            sudo useradd -m "$name"
            echo -e "${GREEN}User $name created${RESET}"
        fi
    done < "$file"
}


setup_projects() {
    user=$1
    count=$2
    path="/home/$user/projects"
    mkdir -p "$path"
    for ((i=1; i<=count; i++)); do
        p="$path/project$i"
        mkdir -p "$p"
        echo "Project$i created by $user on $(date)" > "$p/README.txt"
        chmod 755 "$p"
        chmod 640 "$p/README.txt"
        chown -R "$user:$user" "$p"
        echo -e "${GREEN}Project$i ready${RESET}"
    done
}

# ----- System Report -----
sys_report() {
    out=$1
    {
        echo "Disk Usage:"; df -h
        echo -e "\nMemory:"; free -h
        echo -e "\nCPU Info:"; lscpu | grep "Model name"
        echo -e "\nTop 5 Memory Processes:"; ps aux --sort=-%mem | head -6
        echo -e "\nTop 5 CPU Processes:"; ps aux --sort=-%cpu | head -6
    } > "$out"
    echo -e "${GREEN}Report saved to $out${RESET}"
}

# ----- Process Management -----
process_manage() {
    user=$1
    action=$2
    case $action in
        list_zombies)
            ps -u "$user" -o pid,stat,comm | grep 'Z'
            ;;
        kill_zombies)
            echo "Cannot kill zombie processes directly!"
            ;;
        *)
            echo "Invalid action"
            ;;
    esac
}

# ----- Permission & Ownership -----
perm_owner() {
    user=$1
    path=$2
    per=$3
    own=$4
    grp=$5
    chmod -R "$per" "$path"
    chown -R "$own:$grp" "$path"
    echo -e "${GREEN}Permissions & ownership updated${RESET}"
}

# ----- Main: Function Call -----
case $1 in
    add_users) add_users "$2" ;;
    setup_projects) setup_projects "$2" "$3" ;;
    sys_report) sys_report "$2" ;;
    process_manage) process_manage "$2" "$3" ;;
    perm_owner) perm_owner "$2" "$3" "$4" "$5" ;;
    *)
        echo -e "${RED}Invalid mode!${RESET}"
        ;;
esac


