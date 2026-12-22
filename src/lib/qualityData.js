/* The Tested page. No test counts or server versions here on purpose: both
 * change with every release and nobody remembers to update them. */

export const TESTED = [
	['Real servers', 'Plex, Jellyfin, Emby and Navidrome run in a lab, with two people playing music on each.'],
	['Real players', 'MPD, Lyrion and Music Assistant run there too. UPnP is tested with software players.'],
	['Both databases', 'Every end-to-end test runs on SQLite and again on Postgres.'],
	['A real history', 'Upgrades are tried on years of real listening, not only on tidy sample data.'],
	['Small hardware', 'The demo runs on a Raspberry Pi with 512 MB of memory.']
];

/* Rechecked against v0.141.0. Take one out when it stops being true. */
export const GAPS = [
	['Roon', 'Not yet tried with a real Roon Core.'],
	['Star ratings', 'Turning ratings into loves is proven on Navidrome only.'],
	['Radio receivers', 'DAB+ and FM work with recordings, but haven’t been tried on a real aerial.'],
	['UPnP devices', 'Makers bend the rules, so some streamers may misbehave.'],
	['TIDAL playlists', 'Sending one hasn’t been confirmed against TIDAL itself.'],
	['Sound maps', 'Positions belong to artists, not to single recordings.'],
	['Imported listens', 'They rarely say what format you heard, so most have no score.'],
	['Other servers', 'You can’t follow someone on a different Tapedeck yet.']
];
