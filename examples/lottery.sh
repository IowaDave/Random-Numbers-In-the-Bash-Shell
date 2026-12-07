#!/usr/bin/bash
# lottery.sh - simulate drawing numbers for a popular lottery
#

source irandom.lib

function exists_in
# usage: exists_in arrayarg numberarg
#   where: arrayarg is the name of an indexed array
#          numberarg expresses a numeric value
{
	local -n arrayarg=$1
	local numberarg=$2
	for i in ${arrayarg[@]}
	do
		if [[ $i == $numberarg ]] 
		then
			return 0 # true
		fi
	done
	return 1 # false
}

declare -a whiteball


# initiate array with first white ball number
whiteball[0]=$(irandom 1 69)

# draw four additional white balls
until (( ${#whiteball[@]} > 4 ))
do
	randnum=$(irandom 1 69)
	while exists_in whiteball $randnum
	do
		randnum=$(irandom 1 69)
	done
	whiteball+=( $randnum ) # add new randnum to the array
done

# sort the white ball array
whiteball=( $(echo $(printf '%d\n' "${whiteball[@]}" | sort -n) ) )


# draw one red ball
redball=$(irandom 1 26)

# display the results

echo
# echo -n "White balls: $(echo $(printf '%d\n' "${whiteball[@]}" | sort -n))"
echo -n "White balls: ${whiteball[@]}   "
echo "Red ball: $redball"
echo
