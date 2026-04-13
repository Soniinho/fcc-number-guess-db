#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

NUMBER=$(( RANDOM % 1001 ))
GUESS_NUMBER=-1

echo Enter your username:
read USERNAME
USERNAME=${USERNAME:0:22}

USERNAME_QUERY=$($PSQL "SELECT games_played, best_game FROM users WHERE username = '$USERNAME'")

if [[ -z $USERNAME_QUERY ]]
then
	REGISTER=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
	echo Welcome, $USERNAME! It looks like this is your first time here.
	GAMES_PLAYED=0
else
	IFS='|' read GAMES_PLAYED BEST_GAME <<< "$USERNAME_QUERY"
	echo Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses.
fi

GUESS_COUNT=0

echo "Guess the secret number between 1 and 1000:"
until (( GUESS_NUMBER == NUMBER ))
do
	read GUESS_NUMBER

	if [[ ! $GUESS_NUMBER =~ ^[0-9]+$ ]]
	then
		echo "That is not an integer, guess again:"
	elif (( GUESS_NUMBER > NUMBER ))
	then
		echo "It's lower than that, guess again:"
	elif (( GUESS_NUMBER < NUMBER ))
	then
		echo "It's higher than that, guess again:"
	fi

	((GUESS_COUNT++))
done

echo You guessed it in $GUESS_COUNT tries. The secret number was $NUMBER. Nice job!

if [[ -z $BEST_GAME || $GUESS_COUNT -lt $BEST_GAME ]]
then
	UPDATE_USER=$($PSQL "UPDATE users SET best_game=$GUESS_COUNT WHERE username='$USERNAME'")
fi

IC_GAMES_PLAYED=$($PSQL "UPDATE users SET games_played = games_played + 1 WHERE username='$USERNAME'")
