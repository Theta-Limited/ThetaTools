#!/bin/bash

# get the geoidoffset lat,lon from REST API server

# pull in API key from env variable
API_KEY=$OPENATHENA_API_KEY

LAT="$1"
LON="$2"
MODEL="$3"
HOST="$4"
PORT="$5"

# check to make sure we have all the args we need
if (( $# != 5)); then
    echo "Usage: getgeoidoffset.sh lat lon model host port"
    exit
fi

URL="http://$HOST:$PORT/api/v1/openathena/dem/geoidoffset?lat={$LAT}&lon={$LON}&model={$MODEL}&apikey=$API_KEY"

CURL_CMD="curl -s -X GET -H 'Content-Type: application/json' '$URL' "

output=$(eval $CURL_CMD)
echo $output
echo
