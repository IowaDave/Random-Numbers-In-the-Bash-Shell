# Random Numbers in the *Bash* Shell

* Discover ways to get random numbers into scripts and programs 
written for the *bash* shell of a Gnu/Linux computer.

* Explore examples using the shell to simulate games of chance 
such as coin flipping, roulette, dice, 
card shuffling, lottery numbers and Bingo.

* Find a custom-written function designed to return random
integers in a range between two, arbitrary values
such as { 0 to 51 }, { 1 to 6 }, or { 61 to 75 }.
It takes special care to ensure that each value
in the range has equal probability of occurrence.

## Quick and Dirty Random Numbers For Readers In A Hurry

_Bash_ has two, built-in variables that return a different number
every time they are acessed. The Linux file system supports
a third way, via a short shell script.

1. The legacy, built-in, 16-bit variable, ```RANDOM```

<blockquote>

```Shell.bash
myVar=$RANDOM
echo $myVar
```

See also an excerpt from the *Bash* Manual for [RANDOM](#random).

Note that writing a *seed* value to ```RANDOM``` causes it 
to repeat a definite sequence of numbers 
that only *appear to be* randomly distributed. 

You can make ```RANDOM``` repeat itself.

```Shell.bash
# enter a seed
RANDOM=12345
echo $RANDOM # gives 25202
echo $RANDOM # gives 15552
echo $RANDOM # gives 10638
# re-enter the same seed 
RANDOM=12345 # repeat the seed
echo $RANDOM # gives (again) 25202
echo $RANDOM # gives (again) 15552
echo $RANDOM # gives (again) 10638
```

</blockquote>

2. The new (since perhaps year 2020?), improved, built-in, 
32-bit variable, ```SRANDOM```

<blockquote>

```Shell.bash
myVar=$SRANDOM
echo $myVar
```

See also an excerpt from the *Bash* Manual for [SRANDOM](#srandom).

Note that, unlike ```RANDOM```, the ```SRANDOM``` variable 
cannot be seeded, which means that program code
cannot instruct it to repeat a definite sequence of values.

A version of *Bash* that has come pre-installed on Mac computers
might be too old to have the ```SRANDOM``` built-in variable.
Fortunately, as with many Unix/Linux installations these days,
Mac OS since at least version 11 (Big Sur) has included
a file named */dev/urandom*. It may serve in place of SRANDOM.

NOTE: a function named *iUrandom*, 
implementing the use of */dev/urandom*,
is now included in [the *irandom* library](#the-irandomlib-library) 
found in the examples directory of this repository.

How *iUrandom* works is depicted next, below.

</blockquote>

3. Write your own *pipeline* of simple commands to get
randomly distributed numbers from */dev/urandom*.
For example:

<blockquote>

```Shell.bash
myVar=$(dd if=/dev/urandom count=1 bs=4 status=none | od -t u4 -A n | tr -d ' ')
echo $myVar
```

The ```bs=4``` and ```u4``` options 
in the above calls to ```dd``` and ```od```, respectively, 
result in 4-byte, 32-bit unsigned random integers.
Changing those options can change the size (in bits) of the result.

Valid alternatives are:

* The pair, ```bs=1``` and ```u1```, give a one-byte, 8-bit result

* ```bs=2``` and ```u2``` give a two-byte, 16 bit result

* On systems supporting 64-bit integers,
```bs=8``` and ```u8``` will give 64-bit random integers.

</blockquote>

[Back to Top](#random-numbers-in-the-bash-shell)

_Bash_ turns out to be a reasonably complete programming language.
Example programs with this article use *Bash* code 
to simulate some games of chance.

I do not attempt to explain *Bash* coding syntax.
That information is available in the [References](#references).

## Contents

 [Example Programs](#example-programs)
   - [Flip a Coin](#flip-a-coin)<br>
   **HEADS** or **TAILS** based on the least significant bit of a
   (very large) random number. Introduces an interesting function
   to dislay integers in a binary format.
   
   - [Roulette](#roulette)<br>
   Develops a function for returning integers 
   in the range of 0 to 37, inclusive.
   Demonstrates a method for ensuring that 
   each of the possible values has
   equal probability of occurring.
   
   - [Shuffle Cards](#shuffle-cards)<br>
   Introduces a general-purpose random number function, *irandom*,
   that can return random numbers between 0 and a parameter.
   A parameter of 51 is used to generate index numbers
   from 0 to 51 for shuffling an array of 52 playing card symbols.
   
   - [Roll Dice](#roll-dice)<br>
   Uses the *irandom* function, but this time 
   with two parameters, 1 and 6. The function
   returns random values between 1 and 6, inclusive,
   for simulating dice.
   
   - [Test the Dice](#test-the-dice)<br>
   Simulates rolling two dice repeatedly for 3,600 times.
   Gathers statistics for testing the randomness
   of the *irandom* function.
   
   - [The *irandom* Library](#the-irandomlib-library)<br>
   Discusses the *irandom* and *iUrandom* functions 
   plus two others, which are defined in the file *irandom.lib*.
   Example scripts here import the functions when they
   include the file, by means of the *source* command.
   Readers may choose to copy the library and include it in
   their own shell scripts, if they wish.
   
   - [Lottery Numbers](#lottery-numbers)<br>
   Calls the *irandom* function with different sets of parameters
   to select random values in two ranges: 1 through 69 
   and 1 through 26.<br><br>Introduces a function for ensuring 
   that a previously-selected number is not chosen again
   during one play of the game. This precaution is called
   _drawing without replacement_.
   
   - [Bingo!](#bingo)<br>
   Uses the *irandom* function with two parameters, 1 and 75, 
   along with *drawing without replacement*, to prepare an array 
   having all of the numbers 1 through 75
   but in a random order. Goes on to simulate drawing
   Bingo balls out of a tumbler.
   
   - [Bingo Card Maker](#bingo-card-maker)<br>
   Uses the *irandom* function with five, different sets of
   parameters to prepare grids of numbers like
   those found on Bingo game cards.<br><br>
   Demonstrates using the *nameref* property of a variable
   so that a function can receive a parameter by reference
   rather than by value.
      
* [Removing Bias from a Random Simulation](#removing-bias-from-a-random-simulation)
* [References](#references)

## Example Programs

Shell programs are text *scripts* that list a series of command-line
instructions.

This article leaves it to the reader to know, or to learn, how
to prepare a shell script for execution.

All of the examples begin with a *shebang* line, 
giving the pathname to the *Bash* program itself, like this:

```Shell.bash
#!/usr/bin/bash
```

The path to *Bash* may differ in some Unix/Linux implementations; 
revise the example scripts to use the path in your system.

Its purpose is to ensure that *Bash* will be used to execute the
instructions in the script, regardless of what shell might be
running in the command line window.

[Back to Top](#random-numbers-in-the-bash-shell)

[Back to Contents](#contents)


### Flip a Coin

Example script: *coinflip.sh*

Three, short steps:

1. Get a random number.
2. Check the least significang bit (LSB).
3. Print **HEADS** if the LSB is 1, otherwise print **TAILS**.

Also, it prints out the random value to help visualize how it works.

The following illustrates output 
from running the example program.

```Shell.bash
$ ./coinflip.sh
TAILS
Based on this random value:
Decimal:  1306133214
Hex:      4dda02de
Binary:   01001101110110100000001011011110
```

**Bonus Feature!**

_Bash_ does not have a built-in command to display a number
in a binary format. The example script includes
a function, *echo_as_binary*, written for the purpose.

This function is included also in the *irandom.lib* library,
described below.

[Back to Top](#random-numbers-in-the-bash-shell)

[Back to Contents](#contents)


### Roulette

Example script: *roulette.sh*

A Roulette wheel in many American casinos has 38 *pockets* around its rim
where a ball can come to rest.

Two pockets, numbered 0 and 00, are green.
The other 36 pockets are numbered 1 through 36. 
Half of these numbered pockets are black, the others are red.

Random numbers in the range of 0 through 37 are convenient
for simulating Roulette.

Values of 0 through 36 are output as themselves.
37 is converted to 00 for output.

**Special Function**

A single-purpose function named *irandom_37* 
extracts values from SRANDOM into the range 0 through 37.

The script calls the function using *command substitution* syntax,
wrapping it inside parentheses and preceding it with a dollar sign
like this: ```$(irandom_37)```.

In this script the function takes no parameters. For subsequent
examples it was modified so that code can change the
range of random numbers.

**Special Care**

The function takes special care to ensure that each of the values, 
0 through 37, will have an equal chance of showing up.

Similar care needs to be taken for simulating
dice, cards, lotteries and Bingo.

See the section on [Removing Bias from a Random Simulation](#removing-bias-from-a-random-simulation).  

[Back to Top](#random-numbers-in-the-bash-shell)

[Back to Contents](#contents)

### Shuffle Cards

Example script: *cards.sh*

Here the random numbers are used to shuffle elements of an array.

The example script, *cards.sh*, assigns symbols for 52
playing cards to an indexed array named *card*, this way:

```
card=(2H 3H 4H 5H 6H 7H 8H 9H 10H JH QH KH AH \
	  2C 3C 4C 5C 6C 7C 8C 9C 10C JC QC KC AC \
	  2D 3D 4D 5D 6D 7D 8D 9D 10D JD QD KD AD \
	  2S 3S 4S 5S 6S 7S 8S 9S 10S JS QS KS AS)
```

Indexed arrays in *Bash* are zero-indexed. 
It means the index (address) numbers for the card symbols
range from 0 through 51.

Shuffling involves randomly selecting two index numbers,
e.g., *index1* and *index2*, then swapping 
the card symbols at those two addresses.
It needs a way to get random numbers in the range 0 through 51.

**Introducing** ***irandom.lib***

The script uses the *source* command to include functions
defined in another file, named *irandom.lib*.

One of those functions, named *irandom*, 
accepts a parameter giving the maximum number 
desired in the range of random numbers.

When the example program calls *irandom* 
with a single parameter, 51,
the function outputs random values 
in the range of 0 through 51, inclusive.
Using command substitution, the output
can be assigned to a variable.

```
index1=$(irandom 51)
```

The program performs the swap procedure 238 times,
which I believe it needs to do for an adequate shuffle.

[Back to Top](#random-numbers-in-the-bash-shell)

[Back to Contents](#contents)

### Roll Dice

Example script: *dice.sh*

A value of zero (0) is not useful for simulating dice.
Instead, random numbers in the range of { 1 to 6 } work better.

How nice it would be if the *irandom* function could take
two parameters, such as 1 and 6, and then give random numbers
only within that range. Guess what? It does!

The example script uses the *irandom* function 
with the two parameters, 1 and 6. It calls the function
twice, assigning values to variables
representing dice.

```
die_1=$(irandom 1 6)
die_2=$(irandom 1 6)
```

The values for each die and of their total are displayed.

It repeats the procedure twenty times, just for fun.

[Back to Top](#random-numbers-in-the-bash-shell)

[Back to Contents](#contents)

### Test the Dice

Example script: *dicecount.sh*

The script demonstrates a kind of test for how well
the *irandom* function (and, in turn, ```SRANDOM```)
perform as random number generators.

It carries out 3,600 repetitions of the procedure developed 
in the previous example for rolling and totaling two dice.

The script prints out the actual and the hypothetically
expected counts for each possible total of two dice.

You will notice some variation of the actual totals
away from the mathematically expected results.

The random number generator is doing well as long
as the actuals sort-of follow the expected pattern
and do not deviate &ldquo;too far&rdquo;, 
whatever that might mean to you.

Random outcomes are like that in the real world, too.
Even when everything goes as it should, things are
unlikely to turn out exactly as you thought they ought to do.

### The *irandom.lib* Library

Importing the file named *irandom.lib* adds the following
functions to a program.

* *irandom*
* *iUrandom*
* *exists_in* and
* *echo_as_binary*

*irandom* generates randomly-distributed, 32-bit,
unsigned integers within a range that 
user-written code can determine. It draws upon
the ```SRANDOM``` variable built into versions
5 and later of *Bash*. Some Mac OS installations
might not work with this function, if they
do not support the ```SRANDOM``` built-in variable.

The *iUrandom* function is identical to *irandom*
with one difference. It will work on Mac OS and
other Unix/Linux systems
that have the */dev/urandom* file,
regardless of whether that system supports ```SRANDOM```.
In other words, just about any modern Unix/Linux.
It has been tested on Mac OS version 12 (Monterey).

Think of it this way: the *U* stands for *Universal*.

Comments in the code for each function explain how they work.

The file has no *Shebang* line because it is not designed
to be executed by itself. The code it contains
is designed to run only within another, executable script.

The *Bash* command for importing the file is:

```
source functions.lib
```

Your code would need to spell out the path to the file
if it is stored somewhere other than the directory 
in which the script is running.

The *source* command, itself, effectively 
types the text of the functions from
the *irandom.lib* file into the script.
For this reason, the command must precede
code that uses any of the functions.

[Back to Top](#random-numbers-in-the-bash-shell)

[Back to Contents](#contents)


### Lottery Numbers

Example: *lottery.sh*

A lottery popular in the U.S., which need not be named here,
draws five, white balls having numbers in a range of 1 through 69, 
incusive, and then also draws one red ball having a number 
in the range of 1 through 26.

The script imports the *irandom.lib* library then calls the
_irandom_ function with different sets of parameters
to simulate drawing the white and red balls.

Another function from the same library, *exists_in*,
enables the script to keep track of 
which numbers have already been selected,
to avoid drawing the same white balls number again.

[Back to Top](#random-numbers-in-the-bash-shell)

[Back to Contents](#contents)


### Bingo!

Example script: *bingo.sh*

The script prepares an array containing all of the numbers 
ranging from 1 to 75, but in a random order. 

It repeatedly calls the *irandom* function for random numbers
between 1 and 75.

```
randnum=$(irandom 1 75)
```

The *exists_in* function is used to keep track of values
already in the array. New values are added to the array.

After the array is complete, the script simulates 
drawing physical Bingo balls out of a tumbler.
It outputs the values one at a time 
as the user presses the *enter* key.

The values are converted into Bingo-ball names for display.
The names are added to a second array after being dislayed.

Pressing *Ctrl-D* instead of *enter* 
ends the simulated drawing.
The ball names stored in the second array
are displayed, in the order they first appeared.

[Back to Top](#random-numbers-in-the-bash-shell)

[Back to Contents](#contents)

### Bingo Card Maker

Example script: *bingocard.sh*

The example creates a grid of ball names as they might
appear on a Bingo game card.

Each of the five columns is headed 
with a letter from the name of the game.

* Under B, ball numbers range from 1 through 15.
* Under I, from 16 through 30.
* Under N, 31 through 45.
* Under G, 46 through 60.
* Under O, 61 through 75.

An array is declared for each of the five columns. 
A function named *fillColumn*, defined in this script,
is called to fill the array. 

The following code segment declares an array 
for the column under the letter 'O'
and fills it with five, different
random numbers in the range of 61 through 75, inclusive.

```
declare -a O_col
fillColumn O_col 61 75
```

_fillColumn_, in turn, calls the *irandom* function.
Also, it uses the *exists_in* function
to keep track of numbers already selected.

An interesting feature of the *fillColumn* function is that
its *col* variable is declared using the &#8209;*n* option. 

```
local -n col=$1
```

This syntax tells *Bash* to treat *col* (inside the function)
as a *nameref*, that is, as a *reference to another variable*
that was declared outside of the function. 

It enables the function to operate on any array
simply by passing the name of the array
as the first parameter.

---

## Removing Bias from a Random Simulation

The Roulette example is discussed here. However, the subject 
applies equally to examples for 
cards, dice, lottery numbers and Bingo.

An *honest* Roulette wheel needs careful leveling to eliminate
_bias_, that is, a tendency for the ball to land in some spaces 
more often than in others.

The example script, *roulette.sh*, takes the same care 
by discarding some of the
largest numbers that come out of ```SRANDOM```. 
But which ones? And why?

Think about it. The numbers that come out of ```SRANDOM``` are
32-bit, unsigned integers that range from 0 to 4294967295.

Now, a American Roulette simulation needs only the 38 values 
in the range of 0 through 37, inclusive.

A program can get values, in the range 0 to 37, from a 32-bit integer, 
by taking the modulo (that is, the remainder) 
of dividing the integer by 38.

The modulo operator is the percent sign, *%*. A program could write

```
pocket=$(( SRANDOM % 38 )) 
```

and the values of *pocket* would range randomly between 0 and 37.

However, some of those values would be slightly more likely 
than others. _The wheel would be a little bit ***tilted***_, so to speak.

For illustration, consider the following experiments with different
integers that could come out of ```SRANDOM```.

* Case 1: echo $(( 0 % 38 )) displays 0
* Case 2: echo $(( 37 % 38 )) displays 37
* Case 3: echo $(( 38 % 38 )) displays 0
* Case 4: echo $(( 75 % 38 )) displays 37
* Case 5: echo $(( 76 % 38 )) displays 0

==============================================

* Case 6: echo $(( 4294967289 % 38 )) displays 37
* Case 7: echo $(( 4294967290 % 38 )) displays 0
* Case 8: echo $(( 4294967295 % 38 )) displays 5

Cases 1 through 5 demonstrate that every even multiple of 38
restarts the progression at zero.

Case 6 shows that every value of ```SRANDOM``` up to and including
4294967289 can be divided by 38 with a remainder in the range of 0 through 37.
What about values larger than that in Case 6? 

Cases 7 and 8 show that remainders of 0 through 5 can occur one, 
more time. However, values of 6 through 37 cannot, 
because 429467295, the integer examined in Case 8, is the largest
one that can come from ```SRANDOM```.

Said another way, using the remainder, after dividing by 38, of all
possible values of ```SRANDOM``` injects a *bias*.
Remainders of 0 through 5 can occur slightly more often 
than those of 6 through 37.

For a fair game, the simulation must prevent 
those last, few, extra remainders.

To &ldquo;level&rdquo; a simulated Roulette wheel, the program
must first determine the largest value of ```SRANDOM```
for which the divide-by-38 remainder is 37. 
In the example script, the function *irandom&lowbar;37* 
names that integer *max&lowbar;in&lowbar;range*.

Limiting the acceptable range of numbers from ```SRANDOM```
to those between 0 and *max&lowbar;in&lowbar;range*, inclusive,
eliminates the bias. It ensures that every remainder 
of dividing by 38, that is, each of the values 0 through 37, 
can occur the same number of times.

To achieve this result, a while-do-done loop 
rejects values from ```SRANDOM``` 
greater than *max&lowbar;in&lowbar;range*.

The generic *irandom* function defined in the *irandom.lib* 
library file performs a similar procedure.
It adjusts its version of the *max&lowbar;in&lowbar;range* value to
take account of the parameter or parameters passed into it.


[Back to Top](#random-numbers-in-the-bash-shell)

[Back to Contents](#contents)

## References

### The *Bash* Manual

The [*Bash* Manual](https://www.gnu.org/software/bash/manual/bash.html) 
for GNU/Linux installations may be found online. 
It may describe a version of *Bash* newer than the one on your machine,
however.

A well-provisioned installation of *Bash* in a GNU/Linux box will
provide the manual to the locally installed version. Type
```info bash``` in a terminal command-line window.

Excerpts from the *Bash* Manual include:

#### RANDOM

Each  time  this parameter is referenced, it expands to a random
integer between 0 and 32767. Assigning a value to RANDOM 
initialize (seeds) the sequence of random numbers. 
If RANDOM is unset, it loses its special properties, 
even if it is subsequently reset.

#### SRANDOM

This variable expands to a 32-bit pseudo-random number each time
it is referenced. The random number generator is not linear on
systems that support /dev/urandom or arc4random, so each
returned number has no relationship to the numbers preceding it.
The random number generator cannot be seeded, so assignments to
this variable have no effect. If SRANDOM is unset, it loses its
special properties, even if it is subsequently reset.

=========

### Books

I found the following, fairly recent books helpful.

* Shotts, William. *The Linux Command Line, Third Edition*. 2026. 
no starch press. San Francisco, CA.

* Blum, Richard; and Bresnahan, Christine. *Linux Command Line
and Shell Scripting Bible, Fifth Edition*. 2026. John Wiley & Sons.
Hoboken, NJ.

* Newham, Cameron; and Rosenblatt, Bill. *Learning the Bash Shell, 
3rd. Edition*. 2005. O'Reilly Media, Inc. Sebastapol, CA.

* Albing, Carl; and Vossen, J.P. *Bash Idioms*. 2022. O'Reilly Media, Inc.
Sebastapol, CA
