#!/usr/bin/bash
# dice.sh - simulate throwing two dice

source irandom.lib

for i in {1..20}
do
	# first die
	die_1=$(irandom 1 6)

	# second die
	die_2=$(irandom 1 6)

	echo "$die_1 + $die_2 = $(( die_1 + die_2 ))"
done

