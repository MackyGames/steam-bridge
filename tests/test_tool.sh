#!/bin/sh
# Installs the tool in a made-up Steam folder and calls it as Steam for Mac does (its console_log.txt:
# /bin/sh -c "'<tool>/.'/run waitforexitandrun  '<exe>'"), with a made-up game app.
set -u
repo=$(cd "$(dirname "$0")/.." && pwd -P)
tmp=$(mktemp -d)
tmp=$(cd "$tmp" && pwd -P)
trap 'rm -rf "$tmp"' EXIT INT TERM
failed=0
check() { # name, expected, actual
  if [ "$2" = "$3" ]; then echo "ok   $1"; else
    failed=1
    printf 'FAIL %s\n  expected: %s\n  actual:   %s\n' "$1" "$2" "$3"
  fi
}
has() { # name, text, file
  if grep -qF -- "$2" "$3"; then echo "ok   $1"; else failed=1; echo "FAIL $1: no '$2'"; cat "$3"; fi
}

export HOME="$tmp/home" MACKY_STEAM_ROOT="$tmp/it's Steam" MACKY_STEAM_NO_ALERT=1 MACKY_STEAM_NO_SPOTLIGHT=1
unset SteamAppId SteamGameId STEAM_COMPAT_APP_ID SIMS2_GAME_DIR
mkdir -p "$HOME"
tools=$MACKY_STEAM_ROOT/compatibilitytools.d
tool=$tools/macky-games
cli=$repo/macky-steam
log=$HOME/Library/Logs/MackyGames/steam-3314070.log

make_app() {
  mkdir -p "$1/Contents/MacOS"
  cat > "$1/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict><key>CFBundleIdentifier</key><string>$2</string></dict></plist>
P
  cat > "$1/Contents/MacOS/TheSims2" <<'P'
#!/bin/sh
printf '%s\n' "$$" "$SIMS2_GAME_DIR" "$SteamAppId" "$SteamGameId" "$#" "$@" > "$HOME/seen"
exit 7
P
  chmod +x "$1/Contents/MacOS/TheSims2"
}
app="$tmp/My Apps/The Sims 2.app"
make_app "$app" com.mackygames.sims2
root="$tmp/disk/The Sims 2 Legacy Collection"
exe=$root/EP9/TSBin/Sims2EP9.exe
mkdir -p "$root/EP9/TSBin"
: > "$exe"

# --- install ---
"$cli" install --app "$app" > "$tmp/out" 2>&1
check "install needs Steam's folder" 1 $?
mkdir -p "$tools/notproton-x"
echo theirs > "$tools/notproton-x/run"
"$cli" install --app "$app" > "$tmp/out" 2>&1
check "install" 0 $?
check "install leaves no temporary folder" "compatibilitytools.d" "$(ls -A "$MACKY_STEAM_ROOT")"
check "status" "3314070 $app" "$("$cli" status | tail -1)"
make_app "$tmp/Other.app" com.example.other
"$cli" install --app "$tmp/Other.app" > "$tmp/out" 2>&1
check "install refuses an app it does not know" 1 $?
check "and keeps the tool that was there" "3314070 $app" "$("$cli" status | tail -1)"

# --- run, the way Steam calls it ---
quote() { printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"; }
steam_runs() { # verb, exe, extra
  /bin/sh -c "$(quote "$tool/.")/run $1  $(quote "$2") ${3-}"
}
export STEAM_COMPAT_APP_ID=3314070
# exec: the pid of this subshell is the one Steam would be tracking.
(exec /bin/sh -c "$(quote "$tool/.")/run waitforexitandrun  $(quote "$exe") -w 'a b'") &
pid=$!
wait $pid
check "the game's exit code is Steam's" 7 $?
check "the game keeps the pid Steam tracks" "$pid" "$(sed -n 1p "$HOME/seen")"
check "game folder" "$root" "$(sed -n 2p "$HOME/seen")"
check "app id" "3314070 3314070" "$(sed -n 3p "$HOME/seen") $(sed -n 4p "$HOME/seen")"
check "arguments" "2 --exe $exe" "$(sed -n '5,7p' "$HOME/seen" | tr '\n' ' ' | sed 's/ $//')"
has "launch options are in the log" "launch options ignored: -w a b" "$log"

rm "$HOME/seen"
steam_runs run "$MACKY_STEAM_ROOT/legacycompat/iscriptevaluator.exe" "'legacycompat\\evaluatorscript_3314070.vdf'"
check "install script" 0 $?
steam_runs run "$tmp/setup.exe"
check "other helpers fail" 1 $?
check "helpers do not open the game" "no" "$([ -e "$HOME/seen" ] && echo yes || echo no)"
check "getcompatpath" "/a b" "$("$tool/run" getcompatpath "/a b")"

steam_runs waitforexitandrun "$root/EP9/TSBin/Gone.exe"
check "missing exe" 1 $?
: > "$root/Base.exe"
steam_runs waitforexitandrun "$root/Base.exe"
check "another exe" 1 $?
has "another exe, reason" "cannot open Base.exe" "$log"
STEAM_COMPAT_APP_ID=10 steam_runs waitforexitandrun "$exe"
check "game not supported" 1 $?
STEAM_COMPAT_APP_ID=../3314070 steam_runs waitforexitandrun "$exe"
check "an app id is only digits" 1 $?
STEAM_COMPAT_APP_ID=0 SteamAppId=3314070 steam_runs waitforexitandrun "$exe"
check "app id from SteamAppId" 7 $?
# Steam opened from the Dock has no LANG; from a terminal it does.
accents="$tmp/Disco Ñandú/Los Sims"
mkdir -p "$accents/EP9/TSBin"
: > "$accents/EP9/TSBin/Sims2EP9.exe"
for lang in C en_US.UTF-8; do
  LC_ALL=$lang steam_runs waitforexitandrun "$accents/EP9/TSBin/Sims2EP9.exe"
  check "folder with accents, $lang" "$accents" "$(sed -n 2p "$HOME/seen")"
done
mv "$app" "$tmp/moved.app"
steam_runs waitforexitandrun "$exe"
check "app not on this Mac" 1 $?
has "app not on this Mac, reason" "is not on this Mac" "$log"
"$cli" install --app "$tmp/moved.app" > /dev/null
steam_runs waitforexitandrun "$exe"
check "registered again after moving" 7 $?

# --- remove ---
"$cli" remove > /dev/null
check "remove" "notproton-x" "$(ls "$tools")"
check "remove leaves the other tool" theirs "$(cat "$tools/notproton-x/run")"
mkdir "$tool"
"$cli" remove > "$tmp/out" 2>&1
check "remove refuses a folder that is not ours" 1 $?
"$cli" install --app "$tmp/moved.app" > "$tmp/out" 2>&1
check "install refuses it too" 1 $?
check "it is still there" yes "$([ -d "$tool" ] && echo yes)"

[ "$failed" = 0 ] && echo "all passed"
exit "$failed"
