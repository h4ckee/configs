#!/bin/sh

tmpdir="/tmp"
etcdir="/usr/local/etc"
list="preload.lst"

genlist() {
	doas procstat -v "$pid1" "$pid2" | awk '$NF ~ /^\/usr\/local\/(lib\/|llvm[0-9]+\/lib\/|libexec\/Xorg$)/ {print $NF}' | \
	while read -r file; do
		dir=${file%/*}
		base=${file##*/}
		link=${base%%.so*}.so
		if [ -f "$dir"/"$link" ]; then
			printf '%s\n' "$dir/$link"
		else
			printf '%s\n' "$file"
		fi
	done | sort -u > "$1"/"$list"
}

if [ "$DISPLAY" ]; then
	pid1=$(pgrep -xo Xorg)
	pid2=$(pgrep -xo librewolf)
	if [ -f "$etcdir"/"$list" ]; then
		md5sum=$(md5 -q "$etcdir"/"$list")
		genlist "$tmpdir"
		if [ $(md5 -q "$tmpdir"/"$list") != "$md5sum" ]; then
			mv "$tmpdir"/"$list" $(readlink "$etcdir"/"$list")
			echo "$etcdir/$list updated"
		else
			rm "$tmpdir"/"$list"
			echo "$etcdir/$list is up to date"
		fi
	else
		genlist "$etcdir"
		echo "$etcdir/$list created"
	fi
fi
