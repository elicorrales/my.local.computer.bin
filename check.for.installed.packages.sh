#!/usr/bin/env bash

package=$1;
if [ "$package" == "" ];
then
	echo;echo;
	echo NEED A PACKAGE TO FIND;
	echo;echo;
	exit 1;
fi;

echo "APT =============================================";
apt list --installed | grep -i -E ^$package;
echo;
echo "SNAP =============================================";
snap list | grep -i -E ^$package;
echo;
echo "FLATPAK =============================================";
flatpak list | grep -i -E ^$package;
echo;

