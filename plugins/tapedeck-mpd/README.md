Tapedeck can watch an MPD server by itself, but only while it can reach it. `tapedeck-mpd` runs on
the MPD side instead, so a laptop keeps its listens until it's back home.

## What it sends

- **Listens and skips**, by your deck's own rule for when a play counts, with how much you heard.
- **The format MPD decoded**: codec, sample rate, bit depth and DSD.
- **The output it played through**, which finds the right signal chain.
- **Your tags**, including MusicBrainz IDs and ISRC.
- **Now playing**, with position and pauses.

Loves from your star ratings, lyrics and covers are there too, off until you turn them on.

## Setting it up

You need Rust 1.95 or newer, and on Linux the SQLite and OpenSSL headers.

```bash
cargo install --locked --git https://codeberg.org/abksh/tapedeck-mpd --tag v1.0.0
```

Create the configuration, set `api_url` in it to your deck's address, then pair:

```bash
tapedeck-mpd --create-default-config
tapedeck-mpd --pair
```

`tapedeck-mpd --preview` shows what your deck would make of the current song, without storing it.

**[The full guide](https://docs.tapedeck.cc/guides/mpd/)** covers running it with systemd, every option,
and what to check if nothing arrives.

## Good to know

- Don't also add the same MPD under Settings → Sources. Use one or the other.
- It only speaks to Tapedeck. For ListenBrainz alone, use the original
  [listenbrainz-mpd](https://codeberg.org/elomatreb/listenbrainz-mpd).

## Licence

AGPL-3.0, like the original.
