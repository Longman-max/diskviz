#!/bin/bash

# Disk Usage Visualizer
# Shows top space-consuming directories/files with ASCII bars
# Usage: ./diskviz.sh [path] [limit]

# Defaults
TARGET="${1:-.}"      # Default: current dir
LIMIT="${2:-10}"      # Default: show top 10

# Check if 'du' and 'sort' are available
for cmd in du sort awk; do
    if ! command -v $cmd &> /dev/null; then
        echo "Error: $cmd is not installed."
        exit 1
    fi
done

echo "📂 Disk Usage in: $TARGET"
echo "-----------------------------------"

# Get sizes (in MB) and sort
du -sh "$TARGET"/* 2>/dev/null | sort -hr | head -n "$LIMIT" | awk '
{
    size=$1
    path=$2
    gsub(/^[ \t]+|[ \t]+$/, "", size)
    sizes[NR]=size
    paths[NR]=path

    # Convert human-readable sizes (K, M, G) into numeric MB
    if(size ~ /K$/) val=substr(size,1,length(size)-1)/1024
    else if(size ~ /M$/) val=substr(size,1,length(size)-1)
    else if(size ~ /G$/) val=substr(size,1,length(size)-1)*1024
    else if(size ~ /T$/) val=substr(size,1,length(size)-1)*1024*1024
    else val=size

    values[NR]=val
    if(val>max) max=val
}

END {
    for(i=1;i<=NR;i++) {
        bar_len = int((values[i]/max)*40)  # max 40 chars bar
        bar = ""
        for(j=0;j<bar_len;j++) bar=bar"#"
        printf "%-8s %-30s %s\n", sizes[i], paths[i], bar
    }
}'

