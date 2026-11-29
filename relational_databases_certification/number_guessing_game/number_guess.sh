#!/bin/bash


PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

RAND_NUM=$((RANDOM % 1000 + 1))

echo 'Enter your username:'
read USERNAME
WON=FALSE
NO_OF_GUESSES=0

FOUND_USER=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME'")

if [[ -z $FOUND_USER ]]
then
  INSERT_NEW_USER=$($PSQL "INSERT INTO users(username) VALUES ('$USERNAME')")
  if [[ $INSERT_NEW_USER == 'INSERT 0 1' ]]
  then
    echo "Welcome, $USERNAME! It looks like this is your first time here."
  else
    echo "Something went wrong while inserting your username into the database."
  fi
else
  USER_STATS=$($PSQL "SELECT COUNT(game_id), MIN(guesses) FROM games WHERE user_id = $FOUND_USER")

  IFS='|' read -r GAMES_PLAYED MIN_GUESSES <<< "$USER_STATS"

  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $MIN_GUESSES guesses."
fi


while [[ $WON == FALSE ]]
do
  echo "Guess the secret number between 1 and 1000:"
  read -r USERS_GUESS
  if [[ $USERS_GUESS =~ ^[0-9]+$ ]]
  then
    NO_OF_GUESSES=$((NO_OF_GUESSES + 1))
    if [[ $USERS_GUESS -lt $RAND_NUM ]]
    then
      echo "It's higher than that, guess again:"
    elif [[ $USERS_GUESS -gt $RAND_NUM ]]
    then
      echo "It's lower than that, guess again:"
    else
      USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME'")
      INSERT_NEW_GAME=$($PSQL "INSERT INTO games(user_id, guesses) VALUES ('$USER_ID', '$NO_OF_GUESSES')")
       
      echo "You guessed it in $NO_OF_GUESSES tries. The secret number was $RAND_NUM. Nice job!"
      exit 0
    fi
  else
    echo "That is not an integer, guess again:"
  fi
done