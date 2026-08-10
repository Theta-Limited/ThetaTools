#!/bin/bash

API_KEY=$OPENATHENA_API_KEY

URL="http://localhost:8000/api/v1/openathena/location?apikey=$API_KEY"

# way out in north atlantic; should not be covered
# by cop30
# 36.82507355096559, -47.36503201943021

echo "URL is $URL"

curl -X POST $URL -H "Content-Type: application/json" -d '
{"GPS Latitude" : "36.82507355096559",
"GPS Longitude" : "-47.36503201943021",
"dataset": "maritime",
"Focal Length" : "6.72",
"ImageWidth" :  "4032",
"ImageHeight" : "3024",
"Camera:Roll" : "0.0",
"Digital Zoom Ratio" : "1.0",
"GPS Altitude" : "1500",
"drone:GimbalPitchDegree" : "41.40",
"drone:GimbalYawDegree" : "156.30",
"Camera Make" : "CUSTOM",
"Camera Model" : "DRONEMODEL",
"isThermal" : "false",
"widthPixels": "4096",
"heightPixels": "3320",
"ccdWidthMMPerPixel": "0.002225663181466/1.0",
"ccdHeightMMPerPixel": "0.002221383424304/1.0",
"lensType": "fisheye",
"poly0": "0.0",
"poly1": "1.0",
"poly2": "-0.0561106",
"poly3": "0.0350564",
"poly4": "-0.0953153",
"c": "2203.93",
"d": "0.0",
"e": "0.0",
"f": "2203.93",
"xprop" : "0.25",
"yprop" : "0.25",
"request_uid": "feedface"
}'
