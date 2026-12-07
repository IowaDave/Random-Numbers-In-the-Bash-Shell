#!/usr/bin/bash
# bingocard.sh - prepare a random Bingo game card
#

source irandom.lib

function fillColumn
# usage: fillColumn arrayname from to
#   where: 'arrayname' is the name of an indexed array
#          '_from' is smallest number in the desired range
#          '_to' is the largest number in the desired range
#          '_from' < '_to'
# fill the array parameter with five random numbers
{
	local -n col=$1 # refers to arrayname argument
	local _from=$2
	local _to=$3
	if (( _to < _from ))
	then
	    _from=$3
	    _to=$2
	fi
	
	randnum=$(( $(irandom _from _to) ))
	col[0]=$randnum
	while (( ${#col[@]} < 5 ))
	do
		randnum=$(( $(irandom _from _to) ))
		while exists_in col $randnum
		do
			randnum=$(( $(irandom _from _to) ))
		done
		col+=( $randnum )
	done
}

declare -a B_col 
fillColumn B_col 1 15

declare -a I_col
fillColumn I_col 16 30

declare -a N_col
fillColumn N_col 31 45

declare -a G_col
fillColumn G_col 46 60

declare -a O_col
fillColumn O_col 61 75

printf "\n    B     I     N     G     O\n\n"
for i in {0..4}
do
	printf '%6s' "${B_col[$i]}"
	printf '%6s' "${I_col[$i]}"
	if (( i == 2 ))
	then
		printf '%7s' "FREE"
		printf '%5s' "${G_col[$i]}"
    else
		printf '%6s' "${N_col[$i]}"
		printf '%6s' "${G_col[$i]}"
	fi
	printf '%6s\n\n' "${O_col[$i]}"
done
