#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

# Empty the table first
echo $($PSQL "TRUNCATE teams, games RESTART IDENTITY")

# Get unique teams
UNIQUE_TEAMS=$(cut -d, -f3,4 games.csv | tail -n +2 | tr ',' '\n' | sort -u)
#echo "$UNIQUE TEAMS" 

# Prepare for insert
VALUES=$(echo "$UNIQUE_TEAMS" | sed "s/.*/('&')/" | sed '$!s/$/,/')
#echo "$VALUES"

# Insert each team
INSERT_UNIQUE_TEAMS=$($PSQL "INSERT INTO teams(name) VALUES $VALUES")
#echo "$INSERT_UNIQUE_TEAMS"
echo -e "\n~~ Unique Teams Table ~~"
echo "$($PSQL "SELECT * FROM teams" -P format=aligned -P tuples_only=off)"

# Get games
GAMES=$(tail -n +2 games.csv)
#echo "$GAMES"

# Prepare for insert
GAMES_VALUES=$(echo "$GAMES" | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS

do

  # Look up both ids
  WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
  OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")
  echo "('$YEAR', '$ROUND', '$WINNER_ID', '$OPPONENT_ID', '$WINNER_GOALS', '$OPPONENT_GOALS')"

# Add comma
done | sed '$!s/$/,/')
#echo "$GAMES_VALUES"

# Insert games
INSERT_GAMES=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES $GAMES_VALUES")
#echo "$INSERT_GAMES"
echo -e "\n~~ Games Table ~~"
echo "$($PSQL "SELECT * FROM games" -P format=aligned -P tuples_only=off)"