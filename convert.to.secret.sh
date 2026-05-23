#!/bin/bash

# Replace with your bank code
code="54VU PH2Y K5FC NYVN 2R6E 2F2J F64M 4QSK";

# Step 1: Remove spaces/dashes and convert to uppercase
raw=$(echo "$code" | tr -d ' -' | tr '[:lower:]' '[:upper:]')

# Step 2: Map invalid base32 digits
# 0->O, 1->L, 8->B, 9->I
fixed=$(echo "$raw" | sed -e 's/0/O/g' -e 's/1/L/g' -e 's/8/B/g' -e 's/9/I/g')

# Step 3: Check for invalid characters
invalid=$(echo "$fixed" | sed 's/[A-Z2-7]//g')

if [ -n "$invalid" ]; then
    echo "Invalid base32 characters found: $invalid"
else
    echo "Base32-compatible string: $fixed"
fi

