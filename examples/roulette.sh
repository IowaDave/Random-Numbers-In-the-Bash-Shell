#!/usr/bin/bash
# roulette.sh - simulate one play of a roulette wheel
#
function irandom_37
# Called using command substitution,
# returns a random, IID (independent, identically distributed)
# value in the range 0 through 37, inclusive.
#
# usage: $(irandom_37)

{
    # First, determine the maximum 32-bit integer
    # for which the remainder after dividing by 38
    # will be 37.

    # There are shorter algorithms for doing this;
    # however, the following is easier to read
    # and gets the correct result.
    
    # Begin with the maximum, unsigned, 32-bit value
    max_in_range=4294967295 # $(( (2**32) - 1 ))
    # divide it by 38, giving an integer quotient
    (( max_in_range = max_in_range / 38 ))
    # multiply the quotient by 38
    (( max_in_range = max_in_range * 38 ))
    # subtract 1, to exclude the final multiple of 38
    (( max_in_range = max_in_range - 1 ))

    # Next, get random, 32-bit values from SRANDOM
    # until one is found that is
    # less than or equal to 'max-in'range'.
    randval=$SRANDOM
    while (( randval > max_in_range ))
    do
	randval=$SRANDOM
    done
    	      
    # Use the modulo operator ( % ) of integer arithmetic
    # to obtain the remainder after dividing by 38.
    randval=$(( randval % 38 ))

    # return the result to the caller by outputting it
    echo $randval
}

# show the results of calling the function 20 times.
for i in {1..20}        #repeat the following 20 times
do
    pocket=$(irandom_37)
	case $pocket in 
	       	1 | 3 | 5 | 7 | 9 | 12 | \
		14 | 16 | 18 | 19 | 21 | \
		23 | 25 | 27 | 30 | 32 | \
		34 | 36) \
			echo "Red $pocket"
			;;
		2 | 4 | 6 | 8 | 10 | 11 | \
		13 | 15 | 17 | 20 | 22 | \
		24 | 26 | 28 | 29 | 31 | \
		33 | 35) \
			echo "Black $pocket"
			;;
		0 | 00) \
			echo ">> Green $pocket <<"
			;;
	esac	
done
