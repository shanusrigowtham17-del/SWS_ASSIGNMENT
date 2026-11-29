#!/bin/bash
generate_report(){
    report="reports/report_$(date +%Y%m%d_%H%M%S).txt"
    {
        echo "PUBLIC TRANSPORT DELAY REPORT"
        echo "Generated: $(date)"
        awk -F, 'NR > 1 { count++ } END { print "Current services:", count + 0 }' "$services"

        awk -F, 'NR > 1 {
                count++
                total += $3

                if ($3 > 0)
                    delayed++
                else
                    ontime++

                if ($3 > max) {
                    max = $3
                    worst = $2 " on " $1
                }
            }

            END {
                print "Total records:", count + 0
                print "On time:", ontime + 0
                print "Delayed:", delayed + 0

                if (count > 0) {
                    printf "Average delay: %.2f minutes\n", total / count
                    printf "On-time rate: %.2f%%\n", 100 * ontime / count
                    print "Maximum delay:", max + 0, "minutes", worst
                } else {
                    print "No delay records yet"
                }
            }
        ' "$delays"
    } > "$report"

    cat "$report"

    echo "Report saved in $report"
}
