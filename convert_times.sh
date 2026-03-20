#!/bin/zsh
while IFS= read -r line; do
    if [[ $line =~ '^: ([0-9]{10}):0;(.*)' ]]; then
        timestamp=${match[1]}
        command=${match[2]}
        new_date=$(date -r $timestamp +"%Y/%m/%d %H:%M")
        echo ": $new_date:0;$command"
    else
        echo "$line"
    fi
done < ~/.zsh_history > ~/.converted_history

