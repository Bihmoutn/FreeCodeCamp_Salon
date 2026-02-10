#!/bin/bash
echo -e "\n~~~~~ MY SALON ~~~~~\n"

PSQL="psql --username=postgres --dbname=salon -t --no-align -c"
LIST_SERVICE=$($PSQL "SELECT * FROM services")



MAIN_MENU(){
  if [[ ! -z $1 ]]
  then
    echo -e "\n$1"
  else
    echo -e "Welcome to My Salon, how can I help you?\n"
  fi
  echo $LIST_SERVICE | sed 's/ /\n/g;s/|/) /g'
  read SERVICE_ID_SELECTED
  
  case $SERVICE_ID_SELECTED in
    1) ADD_APPOINTMENT 1 ;;
    2) ADD_APPOINTMENT 2 ;;
    3) ADD_APPOINTMENT 3 ;;
    *) MAIN_MENU "I could not find that service. What would you like today?" ;;
  esac
}

ADD_APPOINTMENT(){
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE
  PHONE_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
  if [[ -z $PHONE_ID ]]
  then
    echo -e "\nI don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME
    INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(name,phone) VALUES('$CUSTOMER_NAME','$CUSTOMER_PHONE')")
  fi
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$1")
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")
  echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
  read SERVICE_TIME
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
  ADD_APPOINTMENTS=$($PSQL "INSERT INTO appointments(customer_id,service_id,time) VALUES($CUSTOMER_ID,$1,'$SERVICE_TIME')")
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$1")
  echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."


}
MAIN_MENU
