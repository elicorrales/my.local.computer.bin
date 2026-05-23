#!/usr/bin/bash
while true;
do
    ps -ef| grep rpc-proxy-server |grep -v grep;
    ls ~/Documents/DEVELOPMENT/SimpleWebPageCryptoWallet/all-my-money-bags-lockfiles/*proxy* 2>/dev/null;
    cat ~/Documents/DEVELOPMENT/SimpleWebPageCryptoWallet/all-my-money-bags-lockfiles/*proxy* 2>/dev/null;
    sleep 0.5;
    echo "-------";
done;
