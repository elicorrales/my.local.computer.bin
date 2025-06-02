#!/bin/bash

# Configurable thresholds
SHIB_THRESHOLD=0.00002
DGB_THRESHOLD=0.012

# Get current prices from CoinGecko API
SHIB=$(curl -s "https://api.coingecko.com/api/v3/simple/price?ids=shiba-inu&vs_currencies=usd" | jq -r '.["shiba-inu"].usd')
DGB=$(curl -s "https://api.coingecko.com/api/v3/simple/price?ids=digibyte&vs_currencies=usd" | jq -r '.digibyte.usd')

# Output
echo "$(date): SHIB=$SHIB | DGB=$DGB"

# Alert logic
awk "BEGIN {exit !($SHIB > $SHIB_THRESHOLD)}" && echo "🚨 SHIB above $SHIB_THRESHOLD"
awk "BEGIN {exit !($DGB > $DGB_THRESHOLD)}" && echo "🚨 DGB above $DGB_THRESHOLD"

