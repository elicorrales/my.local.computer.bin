#!/usr/bin/bash
path=~/Documents/DEVELOPMENT/SimpleWebPageCryptoWallet/wallet-config/;
while true;
do
    ls $path|grep -v -E "\.js" 2>/dev/null;
    file="$(ls ~/Documents/DEVELOPMENT/SimpleWebPageCryptoWallet/wallet-config|grep -v -E "\.js" 2>/dev/null)";
    if [ "$file" != "" ];
    then
        cat "$path$file";
    fi;
    sleep 0.5;
    echo "-------";
done;
