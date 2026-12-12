# 🌟 Login Banner: **login.zsh**  with Quotes, Emoji

This Zsh environment includes a **login banner system** that injects subtle mood, rotating wisdom,  
and a bit of mechanical sarcasm into each terminal startup — built entirely from local cache and a remote quote API.

---

## ⚙️ What Does It Do?

- 📜 Displays a **random inspirational quote** at login
- 🧠 Shows a **dynamic emoji preamble** with a boot message (because shells deserve ceremony)
- 🌦 (Optional) Prints a cached weather snapshot (`bootstrap/weather.zsh`, 1-hour TTL) when `ZSH_BOOT_WEATHER_ENABLED=true`;
  prefers `weather-cli today --city $ZSH_WEATHER_CITY` (`nils-weather-cli` from `sympoies/nils-alfredworkflow`)
  and falls back to wttr.in
- 🌐 Fetches fresh quotes from a public API (`zenquotes.io`) in the background
- 🗂 Stores up to 100 recent quotes locally in a text file for offline fallback
- 🔒 Prevents duplicate execution when sourced multiple times
- ⏱ Avoids excessive API calls with a **1-hour cooldown window**

---

## 🧾 How It Works

On interactive startup with terminal stdout, the script runs as follows.

1. Checks if it has already run (`_LOGIN_SH_EXECUTED`) and exits early if so
2. Picks a random quote from `$ZDOTDIR/assets/quotes.txt` (if the file exists and is not empty)
3. Falls back to a hardcoded default quote if needed
4. In the background:
   - Calls `zenquotes.io/api/random` (max once per hour)
   - Appends the new quote to the local file (max 100 lines)
   - Updates a timestamp file to control frequency
5. Calls an emoji script (`random_emoji_cmd.zsh`) to inject a random glyph as a boot banner
6. Displays a subtle initialization message before loading the rest of the shell environment:

   ```text
   🌵  Thinking shell initialized. Expect consequences...
   ```

---

## 🧰 Configuration Paths

```zsh
$ZDOTDIR/assets/quotes.txt             # Stored quotes file (text, one per line)
$ZSH_CACHE_DIR/quotes.timestamp        # Last time quote was fetched (unix timestamp)
$ZSH_TOOLS_DIR/random_emoji_cmd.zsh    # Emoji selector script (returns one emoji per call)
$ZDOTDIR/bootstrap/weather.zsh          # Weather helper (weather-cli / wttr.in cache logic)
$ZSH_CACHE_DIR/weather.txt             # Cached weather output (weather-cli or wttr.in)
$ZSH_CACHE_DIR/weather.timestamp       # Last time weather was fetched
```

---

## 🌿 Customization Tips

Want to adjust the mood?

- Change the fallback quote to match your tone
- Swap the boot message (`"Thinking shell initialized..."`) to fit your inner monologue
- Edit `random_emoji_cmd.zsh` to bias emoji toward certain categories (🛠️, 🌊, 🔮…)

Need a silent login? Wrap `login.zsh` in a toggle and only load when `$SHOW_LOGIN_BANNER=true`.

Need weather tweaks? Set `ZSH_WEATHER_CITY=Taipei` (enables the `weather-cli` source),
`ZSH_WEATHER_URL='https://wttr.in/Taipei?0'` (wttr.in fallback), or `ZSH_WEATHER_INTERVAL=900` ahead of
sourcing `.zshrc` to change location/refresh cadence.

For a machine-local default, put the banner toggles and city in `~/.zshenv` or
`$ZDOTDIR/.private/zshenv.zsh` so they are available before `.zshrc` sources the banner scripts:

```zsh
export ZSH_BOOT_WEATHER_ENABLED="${ZSH_BOOT_WEATHER_ENABLED:-true}"
export ZSH_BOOT_QUOTE_ENABLED="${ZSH_BOOT_QUOTE_ENABLED:-true}"
export ZSH_WEATHER_CITY="${ZSH_WEATHER_CITY:-Taipei}"
```

The quote banner rotates from `$ZDOTDIR/assets/quotes.txt`. If that file is missing or empty,
the banner uses the hardcoded fallback quote until the background ZenQuotes fetch can append
new entries. `jq` is required for that background refresh.

---

## 🔁 Output Sample

```text
📜 "Be grateful for what you have now, and nothing should be taken for granted." — Roy T. Bennett
🌵  Thinking shell initialized. Expect consequences...
```

If you want per-file timing output during startup, set `ZSH_DEBUG=1` (and higher levels add more detail).

If you want a one-line enabled feature summary on each startup, set:

```bash
export ZSH_BOOT_FEATURES_ENABLED=true
```

If `ZSH_BOOT_WEATHER_ENABLED=true`, the login banner is preceded by the cached weather snapshot managed by
`bootstrap/weather.zsh` (refreshes once per hour; override via `ZSH_WEATHER_INTERVAL=<seconds>`).

With `weather-cli` + `ZSH_WEATHER_CITY` configured, the snapshot is a compact one-liner
(emoji mapped from the WMO weather code; the ☔ segment is omitted at 0% rain):

```text
🌦  Taipei  25~35°C  ☔ 59%  Drizzle
```

On the wttr.in fallback (no `weather-cli` or no `ZSH_WEATHER_CITY`), the classic ASCII report shows instead:

```text
Weather report: Taipei City, Taiwan

     \  /       Partly cloudy
   _ /"".-.     +25(27) °C
     \_(   ).   ↓ 14 km/h
     /(___(__)  10 km
                0.0 mm
```
