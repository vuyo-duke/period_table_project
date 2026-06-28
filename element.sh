#!/bin/bash

if [ -z "$1" ]
then
echo "Please provide an element as an argument."
exit 0
fi

element="$1"
# Query with pipe separator (default for --no-align)
query_result=$(psql --username=freecodecamp --dbname=periodic_table -t --no-align -c "
    SELECT elements.atomic_number, elements.symbol, elements.name, 
           properties.atomic_mass, properties.melting_point_celsius, 
           properties.boiling_point_celsius, types.type
    FROM elements
    JOIN properties ON elements.atomic_number = properties.atomic_number
    JOIN types ON properties.type_id = types.type_id
    WHERE elements.symbol = '$element' 
       OR elements.name = '$element' 
       OR elements.atomic_number::text = '$element';
")

if [ -z "$query_result" ]
then
echo "I could not find that element in the database."

else
IFS='|' read -r ATOMNUM SYMBOL NAME ATOMMASS MELTPOINT BOILPOINT TYPE <<< "$query_result"
ATOMNUM=$(echo "$ATOMNUM" | sed 's/^ *//;s/ *$//')
SYMBOL=$(echo "$SYMBOL" | sed 's/^ *//;s/ *$//')
NAME=$(echo "$NAME" | sed 's/^ *//;s/ *$//')
ATOMMASS=$(echo "$ATOMMASS" | sed 's/^ *//;s/ *$//')
MELTPOINT=$(echo "$MELTPOINT" | sed 's/^ *//;s/ *$//')
BOILPOINT=$(echo "$BOILPOINT" | sed 's/^ *//;s/ *$//')
TYPE=$(echo "$TYPE" | sed 's/^ *//;s/ *$//')

echo "The element with atomic number $ATOMNUM is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMMASS amu. $NAME has a melting point of $MELTPOINT celsius and a boiling point of $BOILPOINT celsius."
fi
