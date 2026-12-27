#!/bin/bash
# Installs the add-on into a fresh Kodi, opens it, walks through its windows and saves screenshots.
set -eu
OUT=$1; ID=script.lithuanian.namedays; mkdir -p "$OUT" ~/.kodi/addons/$ID ~/.kodi/userdata/addon_data/$ID
cp -r addon.xml default.py service.py LICENSE.txt resources ~/.kodi/addons/$ID/
echo '<settings version="2"><setting id="notify">true</setting></settings>' > ~/.kodi/userdata/addon_data/$ID/settings.xml
cat > ~/.kodi/userdata/advancedsettings.xml <<'X'
<advancedsettings version="1.0"><services><webserver>true</webserver><webserverport>8099</webserverport><webserverauthentication>false</webserverauthentication></services></advancedsettings>
X
cat > ~/.kodi/userdata/guisettings.xml <<'X'
<settings version="2"><setting id="services.webserver">true</setting><setting id="services.webserverport">8099</setting><setting id="services.webserverauthentication">false</setting></settings>
X
export DISPLAY=:77 LIBGL_ALWAYS_SOFTWARE=1
Xvfb :77 -screen 0 1280x720x24 >/dev/null 2>&1 &
sleep 2
kodi --standalone >/dev/null 2>&1 &
rpc() { curl -s -m 10 -H 'Content-Type: application/json' -d "$1" http://127.0.0.1:8099/jsonrpc; }
for i in $(seq 1 60); do rpc '{"jsonrpc":"2.0","id":1,"method":"JSONRPC.Ping"}' | grep -q pong && break; sleep 1; done
shot() { sleep 3; import -window root "$OUT/$1.png"; }
key() { rpc "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"Input.$1\"}" >/dev/null; sleep 1; }
sleep 8
rpc "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"Addons.SetAddonEnabled\",\"params\":{\"addonid\":\"$ID\",\"enabled\":true}}"; echo
sleep 6; import -window root "$OUT/1-notification.png"
rpc "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"Addons.ExecuteAddon\",\"params\":{\"addonid\":\"$ID\"}}"; echo
shot 2-menu
key Select; shot 3-week
key Select; shot 4-day
key Back; key Back; key Down; key Select; shot 5-months
key Select; shot 6-month
key Back; key Back; key Down; key Select; sleep 1
rpc '{"jsonrpc":"2.0","id":1,"method":"Input.SendText","params":{"text":"zivile","done":true}}'; echo
shot 7-search
grep -iE "$ID|EXCEPTION|Traceback" ~/.kodi/temp/kodi.log | cut -c1-250 | tail -20
! grep -q 'Python script returned the following error' ~/.kodi/temp/kodi.log
