#!/usr/bin/env zsh
(($+commands[gopass])) && PASS=gopass || PASS=pass
# https://github.com/Kaggle/kaggle-api/issues/446
echo "export KAGGLE_USERNAME='$($PASS show kaggle/username)'
export KAGGLE_KEY='$($PASS show kaggle/key)'" >pass.sh
echo "CODESTATS_API_KEY='$($PASS show codestats/$HOST)'" >codestats.sh
echo echo "'$($PASS show wakatime/api_key)'" >wakatime.sh
# Windows cannot work. try
# zsh -c ~/.local/share/zinit/plugins/_pass/wakatime.sh
# sh -c will call /system/bin/sh on Android
chmod +x wakatime.sh
