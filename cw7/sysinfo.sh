#!/bin/bash

cpu() {
    echo "CPU: $(grep -m 1 "model name" /proc/cpuinfo | cut -d ":" -f 2 | sed 's/^ *//')"
}

ram() {
    free -m | awk 'NR==2{
        used = $3
        total = $2
        percent = int(used / total * 100)
        printf "RAM: %d / %d MiB (%d%% used)\n", used, total, percent
    }'
}

load() {
    awk '{printf "Load: %.2f, %.2f, %.2f\n", $1, $2, $3}' /proc/loadavg
}

uptime() {
    local seconds=$(awk '{print int($1)}' /proc/uptime)

    local days=$((seconds / (60*60*24)))
    local hours=$((seconds % (60*60*24) / (60*60)))
    local minutes=$((seconds % (60*60) / 60))

    local result="Uptime:"

    if [[ days -gt 1 ]]; then
        result+=" $days days,"
    elif [[ days -eq 1 ]]; then
        result+=" 1 day,"
    fi

    if [[ hours -gt 1 ]]; then
        result+=" $hours hours,"
    elif [[ hours -eq 1 ]]; then
        result+=" 1 hour,"
    fi

    if [[ minutes -eq 1 ]]; then
        result+=" 1 minute"
    else
        result+=" $minutes minutes"
    fi

    echo "$result"
}

kernel() {
    echo "Kernel: $(uname -r)"
}

gpu() {
    local name
    name=$(lspci | grep -m1 -iE 'VGA compatible controller' | cut -d ':' -f 3 | sed 's/^ *//')
    echo "GPU: $name"
}

user() {
    echo "User: $(whoami)"
}

shell() {
    echo "Shell: $(basename $SHELL)"
}

processes() {
    echo "Processes: $(ps -e --no-headers | wc -l)"
}

threads() {
    echo "Threads: $(ps -eLf --no-headers | wc -l)"
}

ip_info() {
    local addresses
    addresses=$(ip -o -4 address show | sed 's/  */ /g' | cut -d ' ' -f 4 | tr '\n' ' ' )
    echo "IP: $addresses"
}

dns() {
    echo "DNS: $(grep "nameserver" /etc/resolv.conf | cut -d ' ' -f 2)"
}

internet() {
    if timeout 1 ping -c 1 8.8.8.8 > /dev/null; then
        echo "Internet: OK"
    else
        echo "Internet: NOT OK"
    fi
}

if [[ $# -eq 0 ]]; then
    cpu
    ram
    load
    uptime
    kernel
    gpu
    user
    shell
    processes
    threads
    ip_info
    dns
    internet
else
    for arg in "$@"; do
        case "${arg,,}" in
            cpu) cpu ;;
            ram) ram ;;
            load) load ;;
            uptime)  uptime_info ;;
            kernel) kernel ;;
            gpu) gpu ;;
            user) user ;;
            shell) shell ;;
            processes) processes ;;
            threads) threads ;;
            ip) ip_info ;;
            dns) dns ;;
            internet) internet ;;
            *)
                echo "Error: unknown argument $(arg)." >&2
                exit 1
                ;;
        esac
    done
fi

exit 0