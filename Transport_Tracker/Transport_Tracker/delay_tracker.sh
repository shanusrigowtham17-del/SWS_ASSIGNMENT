#!/bin/bash

record_delay() {
    echo "Enter service ID:"
    read id || return

    if ! service_exists "$id"; then
        echo "Service not found"
        return
    fi

    echo "Enter delay in minutes (0 to 1440):"
    read minutes || return

    if [[ ! "$minutes" =~ ^[0-9]{1,4}$ ]] || [ "$((10#$minutes))" -gt 1440 ]; then
        echo "Enter a number from 0 to 1440"
        return
    fi

    minutes=$((10#$minutes))

    echo "Enter reason:"
    read reason || return

    if [[ -z "$reason" || "$reason" == *,* ]]; then
        echo "Enter a reason without commas"
        return
    fi

    today=$(date +%F)

    route=$(awk -F, -v id="$id" '
        NR > 1 && $1 == id {
            print $3 "," $4
            exit
        }
    ' "$services")

    awk -F, -v day="$today" -v id="$id" '
        NR == 1 || $1 != day || $2 != id
    ' "$delays" > data/temp.csv

    echo "$today,$id,$minutes,$reason,$route" >> data/temp.csv

    mv data/temp.csv "$delays"

    echo "Delay saved"
}

view_status() {
    today=$(date +%F)

    echo "Status for $today"
    echo "ID | Status | Scheduled arrival | Expected arrival | Reason"

    awk -F, -v day="$today" '
        function clock(m) {
            days = int(m / 1440)
            m = m % 1440

            time = sprintf("%02d:%02d", int(m / 60), m % 60)

            if (days > 0)
                time = time " (+" days "d)"

            return time
        }

        NR == FNR {
            if (FNR > 1 && $1 == day) {
                delay[$2] = $3
                reason[$2] = $4
            }

            next
        }

        FNR > 1 {
            split($5, dep, ":")
            split($6, arr, ":")

            start = dep[1] * 60 + dep[2]
            end = arr[1] * 60 + arr[2]

            if (end < start)
                end += 1440

            if ($1 in delay) {
                status = delay[$1] == 0 ? "On time" : "Delayed"

                print $1 " | " status " | " clock(end) " | " clock(end + delay[$1]) " | " reason[$1]
            } else {
                print $1 " | No update | " clock(end) " | Unknown | Not reported"
            }
        }
    ' "$delays" "$services"
}

view_history() {
    echo "Enter service ID, or press Enter for all history:"
    read id || return

    echo "Date | ID | Minutes | Reason | Origin | Destination"

    awk -F, -v id="$id" '
        NR > 1 && (id == "" || $2 == id) {
            print $1 " | " $2 " | " $3 " | " $4 " | " $5 " | " $6
            found = 1
        }

        END {
            if (!found)
                print "No delay records found"
        }
    ' "$delays"
}
