#!/bin/sh

show_error() {
    mv /usr/share/nginx/html/error.html /usr/share/nginx/html/index.html
    nginx -s reload
}

pat=1

echo "starting nginx..."
nginx -g 'daemon off;' &
echo "nginx started"
sleep 2
echo "Attempting to clone git repo"
if [ -z "$GH_PAT" ]; then
    echo "No PAT set, assuming public repo..."
    pat=0
fi

if [ "$pat" -eq 1 ]; then
    if [ -z "$GH_USER"]; then
        echo "PAT was given but no username was given, exiting..."
        show_error
    fi
fi

if [ -z "$GH_REPO" ]; then
    echo "No github repository set, FAILED TO CLONE REPO!!!"
    show_error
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

nginx -s reload
wait