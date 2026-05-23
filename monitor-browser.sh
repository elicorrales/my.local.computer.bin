#!/usr/bin/bash
while true;
do
    ps -ef| grep SimpleWebPageCryptoWallet |grep -v grep | sed -e 's/^.*DEVELOPMENT\///';
    ls ~/Documents/DEVELOPMENT/SimpleWebPageCryptoWallet/all-my-money-bags-lockfiles;
    cat ~/Documents/DEVELOPMENT/SimpleWebPageCryptoWallet/all-my-money-bags-lockfiles/* 2>/dev/null;
    sleep 0.5;
    echo "-------";
done;
