/* What's new, newest first. A few plain lines per minor release: what someone
 * using Tapedeck would notice. Point releases fold into their minor one. */
export const RELEASES = [
	{
		version: '0.143',
		date: '25 December 2026',
		title: 'Sign in with an account you already have',
		items: [
			'Sign in through an OpenID Connect provider or an LDAP directory',
			'Send a playlist to one library of your media server',
			'Reach outside services through a proxy',
			'Every server setting has a place in one file'
		],
		fixes: 'Music on a WiiM over AirPlay is no longer filed as MP3 or as skipped, and tidying up artists and albums settles in one go.'
	},
	{
		version: '0.142',
		date: '24 December 2026',
		title: 'Clean up listens as they arrive',
		items: [
			'Your own rules: fix names, split joined artists, hold odd listens for review',
			'Name the players that send you listens',
			'Streaks, your busiest week, and how often you repeat a track',
			'Plays over time on artist and album pages',
			'Concerts and music videos from Jellyfin and Emby',
			'Large history imports need far less memory'
		],
		fixes: 'Artists and albums with accented capitals find their listens again, and deleting a listen no longer stops halfway.'
	},
	{
		version: '0.141',
		date: '22 December 2026',
		title: 'Concerts, the rack and network players',
		items: [
			'Log concerts with setlists and tickets',
			'The rack: every artist as a cassette',
			'The radar: new records and shows by artists you play',
			'Watches UPnP/DLNA, MPD, Lyrion and Music Assistant',
			'Radio stations from around the world',
			'Imports from Apple Music and YouTube Music',
			'Custom scoring, feeds, and moving between SQLite and Postgres'
		],
		fixes: 'Playlists find their tracks on Plex, Jellyfin and Emby, and deleting a user removes everything they own.',
		shot: 'concerts',
		alt: 'The Concerts page with an upcoming show and past ones.'
	},
	{
		version: '0.140',
		date: '18 December 2026',
		title: 'An artist map, and fairer scores',
		items: [
			'Artist map and similar artists',
			'Scores measure delivery, not sample rate',
			'Compare any period with the one before',
			'Mark gear as sold, retired or on loan',
			'Concert films and music videos from Plex'
		],
		fixes: 'Cover art works with a local MusicBrainz database.'
	},
	{
		version: '0.139',
		date: '16 December 2026',
		title: 'Every sitting gets a page',
		items: ['Statistics and headlines for each session', 'An overview of how and when you listen', 'Safer MusicBrainz matching, with undo', 'Filters in History'],
		fixes: 'An artist with several names is counted once.'
	},
	{
		version: '0.138',
		date: '11 December 2026',
		title: 'Sessions group themselves',
		items: ['Grouping happens in the background', 'Choose how long a silence ends a session'],
		fixes: 'Lyrics work on Postgres.'
	},
	{
		version: '0.137',
		date: '2 December 2026',
		title: 'Web radio, and a lot of fixes',
		items: ['Add any web station that names its songs'],
		fixes: 'Seven point releases of them: sign-in, imports, Shared Spools, Postgres and the API.'
	},
	{
		version: '0.136',
		date: '1 December 2026',
		title: 'Four new Mixdown styles',
		items: ['Cassette, Signal, Swiss and Bold pop'],
		fixes: 'A Plex play is no longer counted twice.'
	},
	{
		version: '0.135',
		date: '25 November 2026',
		title: 'A Postgres image',
		items: ['Docker images for SQLite and Postgres', 'Mixdown videos without ffmpeg', 'Assistants can set up your signal chains'],
		fixes: 'Spotify imports no longer double up.'
	}
];
