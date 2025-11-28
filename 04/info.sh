#!/usr/bin/env bash

print_info() {
    echo "HOSTNAME = $(hostname)"

    if [[ -f /etc/timezone ]]; then
        TZ_NAME=$(cat /etc/timezone)
    else
        TZ_NAME=$(timedatectl 2>/dev/null | awk -F': ' '/Time zone/ {print $2}' | awk '{print $1}')
    fi

    RAW_OFFSET=$(date +%z)
    SIGN=${RAW_OFFSET:0:1}
    HOUR=${RAW_OFFSET:1:2}
    HOUR=$((10#$HOUR))

    echo "TIMEZONE = ${TZ_NAME:-UTC} UTC $SIGN$HOUR"
    echo "USER = $USER"

    OS_NAME=$(grep '^PRETTY_NAME=' /etc/os-release | cut -d= -f2 | tr -d '"')
    echo "OS = $OS_NAME"

    echo "DATE = $(date '+%d %B %Y %T')"
    echo "UPTIME = $(uptime -p)"

    UPTIME_SEC=$(awk '{print int($1)}' /proc/uptime)
    echo "UPTIME_SEC = $UPTIME_SEC"

    inet_line=$(ip -o -4 addr show scope global 2>/dev/null | head -n1)
    IP=$(echo "$inet_line" | awk '{print $4}' | cut -d/ -f1)
    PREFIX=$(echo "$inet_line" | awk '{print $4}' | cut -d/ -f2)

    prefix_to_mask() {
        local p=$1
        local mask=""
        for i in {1..4}; do
            if [ "$p" -ge 8 ]; then
                mask+=255
                p=$((p-8))
            else
                if [ "$p" -eq 0 ]; then
                    mask+=0
                else
                    mask+=$((256 - 2**(8-p)))
                fi
                p=0
            fi
            [ "$i" -lt 4 ] && mask+=.
        done
        echo "$mask"
    }

    if [ -n "$PREFIX" ]; then
        MASK=$(prefix_to_mask "$PREFIX")
    fi

    GATEWAY=$(ip route 2>/dev/null | awk '/^default/ {print $3; exit}')

    echo "IP = ${IP:-Not available}"
    echo "MASK = ${MASK:-Not available}"
    echo "GATEWAY = ${GATEWAY:-Not available}"

    read -r _ mem_total mem_used mem_free _ < <(free -k | awk '/^Mem:/ {print $1,$2,$3,$4}')

    RAM_TOTAL=$(awk -v v="$mem_total" 'BEGIN {printf "%.3f", v/1024/1024}')
    RAM_USED=$(awk -v v="$mem_used"  'BEGIN {printf "%.3f", v/1024/1024}')
    RAM_FREE=$(awk -v v="$mem_free"  'BEGIN {printf "%.3f", v/1024/1024}')

    echo "RAM_TOTAL = $RAM_TOTAL GB"
    echo "RAM_USED = $RAM_USED GB"
    echo "RAM_FREE = $RAM_FREE GB"

    df -k / | awk 'NR==2 {
        printf "SPACE_ROOT = %.2f MB\n", $2/1024
        printf "SPACE_ROOT_USED = %.2f MB\n", $3/1024
        printf "SPACE_ROOT_FREE = %.2f MB\n", $4/1024
    }'
}