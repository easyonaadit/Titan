#!/bin/bash

# Directory to search
DIR="./Test-Parser-Grammar"

# Find all .java files and run them through ./a.out
find "$DIR" -type f -name "*.java" | while read -r file; do
    echo "Testing $file"
    ./a.out "$file"
done

