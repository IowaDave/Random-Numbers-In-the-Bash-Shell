#!/usr/bin/bash
# dicecount.sh - simulate throwing two dice
#                3,600 times

source irandom.lib

# declare an array to hold sums
# for the 11 different totals
# of two dice
declare -a countof

printf "\nSimulate throwing two dice 3,600 times."
printf "\nCount the number of times each total occurs.\n"
printf "\nRollin' and countin'...\n"
for i in {1..3600}
do
	# first die
	die_1=$(irandom 1 6)

	# second die
	die_2=$(irandom 1 6)

	# take the total of the two dice
	total=$(( die_1 + die_2 ))

	# use the total as an index into the array
	# and increment the value of that member
	(( countof[$total] += 1 ))

	# show progress at 100-iteration intervals
	if ! (( i % 100 )); then echo -n "."; fi 
done

# prepare array of labels for the totals
total=( 2 3 4 5 6 7 8 9 10 11 12 )
printf '\n%-9s' "Total:"
printf '%6s' "${total[@]}"

# prepare array of expected values
expected=( 100 200 300 400 500 600 500 400 300 200 100 )
printf '\n%-9s' "Expected:"
printf '%6s' "${expected[@]}"

printf '\n%-9s' "Actual:"
printf '%6s' "${countof[@]}"

echo; echo

