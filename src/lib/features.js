/* The four feature pages. Keep each section to a sentence or two and let the
 * picture or the mock-up do the rest: the detail belongs on docs.tapedeck.cc,
 * which every section links to.
 *
 * `mock` names a component in lib/mock; `shot` a pair in static/shots. */

const docs = (p) => `https://docs.tapedeck.cc/${p}/`;

export const FEATURES = [
	{
		slug: 'collect',
		name: 'Collect',
		title: 'Play music anywhere. It lands here.',
		blurb: 'Servers, streamers, radio, and the years before you installed it.',
		shot: 'settings-sources',
		sections: [
			{
				title: 'Works with what you have',
				body: 'Tapedeck watches your servers and players, and takes scrobbles from any app that speaks ListenBrainz.',
				mock: 'sources',
				more: docs('tutorials/connect-a-player')
			},
			{
				title: 'Connect a server in a minute',
				body: 'Each person adds their own. Nothing to install on the server.',
				shot: 'settings-sources',
				alt: 'Settings, Sources: Emby, Jellyfin, Navidrome and Plex connected.',
				more: docs('guides/media-servers')
			},
			{
				title: 'Even the radio',
				body: 'Tune in to a station and Tapedeck logs the songs it names. Ads and news stay out.',
				shot: 'radio-tuner',
				alt: 'The radio tuner with presets, scrobble rules and an air log.',
				more: docs('use/radio')
			}
		],
		also: [
			['Forwards', 'to Last.fm, Libre.fm and ListenBrainz, per person.'],
			['Imports', 'your old history, and never sends it on again.'],
			['Exports', 'everything, whenever you like.']
		]
	},
	{
		slug: 'how-you-played-it',
		name: 'How you played it',
		title: 'The same song, on different gear.',
		blurb: 'Signal chains, hours on your headphones, and how well it reached you.',
		shot: 'chains-overview',
		sections: [
			{
				title: 'Listens find their own chain',
				body: 'Set a chain up once. After that you never tag a listen by hand. Try it:',
				mock: 'chain',
				more: docs('concepts/signal-chains')
			},
			{
				title: 'See how it’s all wired',
				body: 'Every piece of gear, the routes through it, and the hours on each one.',
				shot: 'chains-overview',
				alt: 'Signal Chains: hours logged, rooms, and a wiring diagram with one route lit.',
				more: docs('tutorials/first-signal-chain')
			},
			{
				title: 'Did the FLAC survive the trip?',
				body: 'Each listen is scored on how faithfully it reached you, not on its sample rate.',
				mock: 'delivery',
				more: docs('concepts/audio-quality')
			},
			{
				title: 'Disagree? Write your own score',
				body: 'A small script decides what a good listen means to you. Preview it before you apply it.',
				shot: 'custom-scoring',
				alt: 'Custom scoring: a script with a preview of what it changes.',
				more: docs('guides/custom-scoring')
			}
		],
		also: [
			['Compare', 'two chains on the same tracks.'],
			['Track gear', 'you’ve sold, retired or lent out.'],
			['Swap headphones', 'without making a new chain.']
		]
	},
	{
		slug: 'shelf-and-concerts',
		name: 'Shelf & concerts',
		title: 'For the music no app can see.',
		blurb: 'Vinyl, tapes, discs, and the nights you were there.',
		shot: 'concert-page',
		sections: [
			{
				title: 'Drop the needle',
				body: 'One listen per track, logged as it plays. This one runs fast; yours won’t.',
				mock: 'side',
				more: docs('tutorials/first-record')
			},
			{
				title: 'Your whole shelf',
				body: 'Add a record by barcode. Tapedeck keeps the stylus hours.',
				shot: 'shelf-overview',
				alt: 'The Shelf: stylus hours, filters by medium, and records with sides played.',
				more: docs('use/shelf')
			},
			{
				title: 'Keep the ticket',
				body: 'Log a show with its setlist, ticket and notes. The songs can join your history.',
				shot: 'concert-page',
				alt: 'A concert page with a ticket, the setlist and plays around the show.',
				more: docs('use/concerts')
			}
		],
		also: [
			['Bring', 'a DVinyl collection over.'],
			['Print', 'QR labels for your records.'],
			['Fill in', 'a setlist from setlist.fm.']
		]
	},
	{
		slug: 'look-back',
		name: 'Look back',
		title: 'Years of listening, worth browsing.',
		blurb: 'Reports, sessions, maps, lyrics, and every artist on a rack of tapes.',
		shot: 'rack',
		sections: [
			{
				title: 'The rack',
				body: 'Every artist you’ve played, one cassette each. Thicker tapes have more plays.',
				shot: 'rack',
				alt: 'The rack: shelves of cassettes, one pulled out to show its J-card.',
				more: docs('use/artists')
			},
			{
				title: 'Your month, in chapters',
				body: 'Weekly, monthly and yearly reports. Play one as a Mixdown and save the video.',
				shot: 'reports-month',
				alt: 'A monthly report with scrobbles by week and the change from last month.',
				more: docs('use/look-back')
			},
			{
				title: 'Your taste on a map',
				body: 'Where your genres sit on Every Noise at Once, and how you’ve moved.',
				shot: 'genre-map',
				alt: 'The genre map with your genres lit and a path through the years.',
				more: docs('use/look-back')
			},
			{
				title: 'What’s coming next',
				body: 'New records and concerts by artists you already play. Off until you turn it on.',
				shot: 'radar',
				alt: 'The radar: records coming out, records out now, and concerts.',
				more: docs('use/radar')
			},
			{
				title: 'Lyrics you can read',
				body: 'Big enough to read across the room, with Latin letters for twelve languages.',
				shot: 'lyrics-reader',
				alt: 'The lyrics reader showing a Korean line with its romanization.',
				more: docs('use/lyrics')
			}
		],
		also: [
			['Sessions', 'show what made each sitting unusual.'],
			['Liner notes', 'keep what you thought at the time.'],
			['Playlist Lab', 'grows playlists from songs you play.']
		]
	}
];
