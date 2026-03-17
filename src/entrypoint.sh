#!/bin/sh

pat=1

echo "Attempting to clone git repo"
if [ -z "$GH_PAT" ]; then
    echo "No PAT set, assuming public repo..."
    pat=0
fi

if [ "$pat" -eq 1 ]; then
    if [ -z "$GH_USER"]; then
        echo "PAT was given but no username was given, exiting..."
        exit 1
    fi
fi

if [ -z "$GH_REPO" ]; then
    echo "No github repository set, FAILED TO CLONE REPO!!!"
    exit 1
fi

clean_url="${GH_REPO#*github.com/}"
mkdir -p clone-temp

if [ $pat -eq 1 ]; then
    echo "Cloning repository with PAT..."
    git clone https://"$GH_USER":"$GH_PAT"/"$clean_url" clone-temp
fi

if [ $pat -eq 0 ]; then
    echo "Cloning repository normally..."
    git clone "$GH_REPO" clone-temp
fi

rm -rf /usr/share/nginx/html/*
cp -r clone-temp/. /usr/share/nginx/html/

echo "Starting nginx..."
nginx -g 'daemon off;'
echo "nginx started"