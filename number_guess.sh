#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guessing_game -t --no-align -c"
SECRET_NUMBER=$(( $RANDOM % 1000 + 1 ))
echo -n "Enter your username: "
read USERNAME
# Query database for existing user
USER_DATA=$($PSQL "SELECT username, games_played, best_game FROM users WHERE username = '$USERNAME'")
if [[ -z $USER_DATA ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
else
  IFS="|" read USERNAME GAMES_PLAYED BEST_GAME <<< "$USER_DATA"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi
# Initialize guess counter and start game
GUESS_COUNT=0
echo -n "Guess the secret number between 1 and 1000:"
GUESS=-1
until [[ $GUESS -eq $SECRET_NUMBER ]]
do
  # Read the user's guess
  read GUESS
  # Check if the input is valid (is it an integer?)
  if [[ ! $GUESS =~ ^-?[0-9]+$ ]]
then
  # Not an integer - print error and ask again
  echo -n "That is not an integer, guess again:"
  continue
fi
  # Increment the guess counter
  GUESS_COUNT=$((GUESS_COUNT + 1))
  # Give feedback (higher/lower or correct)
  if [ "$GUESS" -gt "$SECRET_NUMBER" ]
then
    echo -n "It's lower than that, guess again:"
elif [  "$GUESS" -lt "$SECRET_NUMBER" ]
then
    echo -n "It's higher than that, guess again:"
fi
done
echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"
# Save game results to database
if [[ -z $USER_DATA ]]
then
  # New user - INSERT
  INSERT_RESULT=$($PSQL "INSERT INTO users(username, games_played, best_game) VALUES('$USERNAME', 1, '$GUESS_COUNT')")
else
  # Returning user - UPDATE with conditional
  if [[ $GUESS_COUNT -lt $BEST_GAME ]]
then
  # This game was BETTER (fewer guesses) - update best_game
  UPDATE_RESULT=$($PSQL "UPDATE users SET games_played = games_played + 1, best_game = $GUESS_COUNT WHERE username = '$USERNAME'")
else
  # This game was NOT better - only update games_played
  UPDATE_RESULT=$($PSQL "UPDATE users SET games_played = games_played + 1 WHERE username = '$USERNAME'")
fi
fi
