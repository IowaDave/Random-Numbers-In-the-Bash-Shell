#!/usr/bin/bash
# coinflip.sh - simulate tossing a coin
# by reading a value from the built-in SRANDOM variable
# then taking the least significant bit (LSB) of that value

function randombit
# indicate whether the least significant bit (LSB)
# of the value returned by the built-in variable SRANDOM
# is '1' (indicate true) or '0' (indicate false).
{
    # Assign a random, 32-bit value 
    # to a script-global variable
    # in order to preserve the 32-bit value available
    # for access later in the program
    randval=$SRANDOM
    
    # Here is all it takes to simulate flipping a coin:
    # isolate the value of the LSB of a random number.
    # Bitwise arithmetic does the job.
    (( randval & 1 ))

    # The "exit status" of the above statement will indicate:
    #   'true' if the LSB evaluates to 1
    #   'false' if the LSB evaluates to 0

    # The exit status of the function will be that of
    # the last statement executed. It means 
    # the function indicates 'true' if the LSB is 1
    # and 'false' if it is 0.
}

echo # output a blank line

# Call the randombit function and assess its exit status
if randombit
then
    # 'true', the LSB was 1
    echo "HEADS"
else
    # 'false', the LSB was 0
    echo "TAILS"
fi

# The above code is sufficient to copy and adapt for other programs.
# Below is some additional code for visualizing what is going on here.

function echoAsBinary
# Custom-written function designed to
# display a 32-bit integer in binary format
# usage: echoAsBinary num
#   where the parameter, 'num', expresses a numeric value
{
    local num=$1
    for i in {31..0}
    do
	# using bitwise shifting, 
	# isolate and output bit 'i' of 'num'
	echo -n $(( (num & (1 << i)) >> i ))
    done
    echo
}

printf "Based on this random value:\n"
printf '%-10s%u\n' "Decimal:" $randval
printf '%-10s%x\n' "Hex:" $randval
printf '%-10s%s\n\n' "Binary:" $(echoAsBinary $randval)
