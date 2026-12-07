#!/usr/bin/bash
# dice.sh - simulate throwing two dice

source irandom.lib

declare -a countof

for i in {2..12}
do
    countof[$i]=0
done


for i in {1..3600}
do
	# first die
	die_1=$(irandom 1 6)

	# second die
	die_2=$(irandom 1 6)

	(( countof[$(( die_1 + die_2 ))] += 1 ))

	if ! (( i % 100 )); then echo -n "."; fi 
done
echo
printf '%6s' "${countof[@]}"

echo; echo

