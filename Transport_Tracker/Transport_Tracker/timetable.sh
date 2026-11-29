#!/bin/bash

view_timetable() {
    echo "Daily timetable"
    echo "An earlier arrival time means arrival on the next day"
    echo "ID | Type | Origin | Destination | Departure | Arrival"

    tail -n +2 "$services" | sort -t, -k5,5 | tr ',' '|'
}

search_timetable() {
    echo "Enter ID, type, origin or destination:"
    read search || return

    if [ -z "$search" ]; then
        echo "Enter a search term"
        return
    fi

    awk -F, -v search="$search" '
        NR > 1 && index(tolower($1 "," $2 "," $3 "," $4), tolower(search)) {
            print $1 " | " $2 " | " $3 " | " $4 " | " $5 " | " $6
            found = 1
        }

        END {
            if (!found)
                print "No services found"
        }
    ' "$services"
}
