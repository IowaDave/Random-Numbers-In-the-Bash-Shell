#!/usr/bin/bash
# bingo.sh - simulates drawing random bingo balls
#
#

# import the random number functions
source irandom.lib

# declare an empty array
declare -a ball  # will come to hold the 1 to 75,
                 # in a random order

# initialize the array with its first random number
ball[0]=$(irandom 1 75)

# fill the array with the remaining 74 numbers
while (( ${#ball[@]} < 75 ))
do
	randnum=$(irandom 1 75)
	# reject numbers already existing in the array
	while exists_in ball $randnum
	do
		# try another number
		randnum=$(irandom 1 75)
	done
	# add the new number to the array
	ball+=( $randnum )
done

# uncomment the next line to output the array of ball numbers
# echo ${ball[@]}

echo "Ready!"
echo "Press 'enter' to 'draw a ball'"
echo "Press Ctrl-D to end the drawing"

# initialize output-related variables

declare -a drawnball
i=0

# display one ball for each press of the 'enter' key
# as if it were being drawn from a bucket
while read int && (( $i < 75 ))
do
	# Bingo ball name prepends a letter to the ball number
	ballnumber=${ball[$i]}
	if (( ballnumber < 16 )); then
		letter='B-'
	elif (( ballnumber > 15 && ballnumber < 31 )); then
		letter='I-'
	elif (( ballnumber > 30 && ballnumber < 46 )); then
		letter='N-'
	elif (( ballnumber > 45 && ballnumber < 61 )); then
		letter='G-'
	else 
		letter='O-'
	fi
	ballname=${letter}${ballnumber}

	# save the ball name for game-end display 
	drawnball[$i]=$ballname

	# output the ball name
	echo $ballname

	# increment the index into the ball number array
	(( i++ ))
done

# pressing Ctrl-D or generating all 75 possible Bingo balls
# ends the simulated drawing of Bingo balls
# Print out only the balls that were drawn, in the order of drawing

echo # blank line 

echo "The following balls were drawn,"

# uncomment the three lines below for sequential order

# echo "in sequential order:"
# echo
# echo ${drawnball[@]}

# uncomment the three lines below for numerical order

echo "in numerical order (B is weird):"
echo
echo $( echo $(printf '%s\n' "${drawnball[@]}" | sort) )

echo # blank line
