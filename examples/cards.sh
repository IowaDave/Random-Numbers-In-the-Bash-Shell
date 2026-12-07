#!/usr/bin/bash
# cards.sh - simulate shuffling a deck of 52 cards
#          - display them as four bridge hands

# include the random number functions
source irandom.lib

# define array of 52 strings representing playing cards
card=(2H 3H 4H 5H 6H 7H 8H 9H 10H JH QH KH AH \
	  2C 3C 4C 5C 6C 7C 8C 9C 10C JC QC KC AC \
	  2D 3D 4D 5D 6D 7D 8D 9D 10D JD QD KD AD \
	  2S 3S 4S 5S 6S 7S 8S 9S 10S JS QS KS AS)


# shuffle by 238 random swaps of two 
# randomly selected cards per each swap
# 2 x 238 = 476 card selections, aiming for > 99%
# probability of swapping all 52 cards at least once
for i in {1..238}
do
	index1=$(irandom 51)  # for array index of 0..51 
	index2=$(irandom 51)  # because arrays are zero-based
	temp=${card[$index1]}
	card[$index1]=${card[$index2]}
	card[$index2]=$temp
done

# simulate dealing four hands of 13 cards each,
# in a 'go-around-the-table' fashion
# like a real life card game
for hand in {0..3}
do
	for (( i=$hand; i<52; i+=4 ))
	do
		printf '%4s' ${card[$i]}
	done
	printf "\n"
done


