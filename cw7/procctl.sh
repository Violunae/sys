#!/bin/bash

top_cpu() {
    ps -eo pid,comm,%cpu,%mem,time --sort=-%cpu | head -n 6 | awk 'NR>0{print (NR==1) ? " " : NR-1, $0}'
}

top_mem() {
    ps -eo pid,comm,%cpu,%mem,time --sort=-%mem | head -n 6 | awk 'NR>0{print (NR==1) ? " " : NR-1, $0}'
}

show_tree() {
    pstree
}

show_name_by_pid() {
    read -p "Enter PID: " pid
    ps -p "$pid" -o comm= || echo "Error: process not found" >&2
}

show_pid_by_name() {
    read -p "Enter process name: " name
    pgrep "^$name$" || echo "Error: process not found" >&2
}

kill_by_pid() {
    read -p "Enter PID: " pid
    kill "$pid" && echo "Process $pid terminated." || echo "Error: process not found" >&2
}

kill_by_name() {
    read -p "Enter process name: " name
    local pid=$(pgrep "^$name$")
    kill "$pid" && echo "Process $pid terminated." || echo "Error: process not found" >&2
}

while true
do
    echo
    echo 'Process Control:'
    echo '1) List top 5 processes by CPU usage'
    echo '2) List top 5 processes by memory usage'
    echo '3) Show process tree'
    echo '4) Show process name by PID'
    echo '5) Show process PID(s) by name'
    echo '6) Kill process by PID'
    echo '7) Kill process by name'
    echo 'q) Exit'

    read -p "Choice: " choice
    echo

    case "${choice}" in
        1) top_cpu ;;
        2) top_mem ;;
        3) show_tree ;;
        4) show_name_by_pid ;;
        5) show_pid_by_name ;;
        6) kill_by_pid ;;
        7) kill_by_name ;;
        q) exit 0 ;;
        *) echo "Error: invalid choice $(choice)." >&2 ;;
    esac
done

exit 1