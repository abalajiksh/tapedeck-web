<script>
	import { SOURCES, FORMATS, LINKS, RELIABILITY } from '$lib/featuresData.js';

	let srcIdx = $state(0);
	let fmtIdx = $state(3);
	let linkIdx = $state(0);

	const src = $derived(SOURCES[srcIdx]);
	const fmt = $derived(FORMATS[fmtIdx]);
	const link = $derived(LINKS[linkIdx]);
	const score = $derived(Math.max(0, fmt.base + link.pen));

	const jump = [
		['#ingest', 'Ingest'],
		['#sources', 'Sources'],
		['#quality', 'Audio quality'],
		['#analytics', 'Analytics'],
		['#writing', 'Writing & lyrics'],
		['#moving', 'Import & export'],
		['#reliability', 'Reliability'],
		['#tested', 'How it\'s tested']
	];
</script>

<svelte:head>
	<title>Features — Tapedeck</title>
	<meta
		name="description"
		content="Everything Tapedeck records — ingest, sources, audio quality scoring, analytics, writing, import and export, and what makes it trustworthy as a system of record."
	/>
</svelte:head>

<header class="page-head">
	<div class="wrap">
		<span class="tag tag-accent-2">Features</span>
		<h1>Everything Tapedeck records, and why it records it that way.</h1>
		<p class="lede">
			Each of these exists because a listening history that quietly guesses is worse than one that
			admits it doesn't know. Where a number is drawn from a narrower population than "everything you
			played", it says so.
		</p>
		<nav class="btn-row jump" aria-label="On this page">
			{#each jump as [href, label] (href)}
				<a class="btn btn-secondary" {href}>{label}</a>
			{/each}
		</nav>
	</div>
</header>

<section id="ingest" class="band surface">
	<div class="wrap">
		<h2 class="h2">Universal ingest, and a proxy in front of both</h2>
		<div class="grid-320 mt">
			<div>
				<p class="para">
					Tapedeck implements the ListenBrainz Core API endpoints a scrobble client actually
					exercises, so Pano Scrobbler, Web Scrobbler, multi-scrobbler and mpdscribble work out of
					the box. Point one at your URL, paste a token, done.
				</p>
				<p class="para">
					Beyond the spec it accepts extended fields for audio quality, device identification, chain
					tagging and session metadata — and reads them back in <code>additional_info</code>, so a
					listen round-trips intact.
				</p>
				<p class="para">
					<strong>It reads forgivingly.</strong> A track number may be <code>7</code> or
					<code>"7/12"</code>; anything unusable costs the track number and never the listen, because
					a whole batch failing over one cosmetic field is the worst possible trade.
				</p>
			</div>
			<div class="col">
				<div class="card elev-sm">
					<div class="card-kicker">Two deliberate differences</div>
					<div class="card-title">Reads need a token</div>
					<p class="card-body">
						On listenbrainz.org a user's listens are public. A self-hosted Tapedeck usually isn't, so
						these endpoints authenticate and return only your own data.
					</p>
				</div>
				<div class="card elev-sm">
					<div class="card-kicker">Two deliberate differences</div>
					<div class="card-title">No MSIDs</div>
					<p class="card-body">
						Listens are keyed by source rather than assigned recording MSIDs. Playlists, lb-radio and
						similar-users return a clean JSON 404 rather than a stub.
					</p>
				</div>
				<div class="card elev-sm">
					<div class="card-kicker">Forwarding</div>
					<div class="card-title">Strictly per user</div>
					<p class="card-body">
						Each account connects its own Last.fm and Libre.fm by OAuth and ListenBrainz by token.
						There are no server-wide credentials, so nothing leaks between users on a shared
						instance. Connect nothing and your listens simply stay local.
					</p>
				</div>
			</div>
		</div>
	</div>
</section>

<section id="sources" class="band">
	<div class="wrap">
		<h2 class="h2">Where listens come from</h2>
		<p class="para wide mt-sm">
			Sources belong to a user, not to the server — each person connects their own token and Tapedeck
			records only that account's playback. As many as you like, of any kind, each with its own name,
			poll interval and filters. Polling is staggered so a household doesn't hit the same server on
			one tick.
		</p>
		<p class="para wide mt-sm">
			Four of them — Plex, Navidrome, Jellyfin and Emby — are polled from <em>real</em> servers on
			every release, two people playing music on each, in
			<a href="/quality/#lab">a lab kept for the purpose</a>. Where a card below says what version it
			was tested against, that is what it means. Roon is the one source with nothing real behind it.
		</p>
		<div class="pillrow mt" role="tablist" aria-label="Source">
			{#each SOURCES as s, i (s.name)}
				<button
					type="button"
					class="pill lg"
					role="tab"
					aria-selected={i === srcIdx}
					onclick={() => (srcIdx = i)}
					style:border-color={i === srcIdx ? 'var(--color-accent)' : 'var(--color-divider)'}
					style:background={i === srcIdx ? 'var(--color-accent)' : 'transparent'}
					style:color={i === srcIdx ? 'var(--color-bg)' : 'var(--color-text)'}>{s.name}</button
				>
			{/each}
		</div>
		<div class="src-split">
			<div class="src-panel">
				<div class="src-head">
					<h3 class="src-name">{src.name}</h3>
					<span
						class="tag"
						style:background={src.ok ? 'var(--color-accent-2-200)' : 'var(--color-accent-200)'}
						style:color={src.ok ? 'var(--color-accent-2-800)' : 'var(--color-accent-800)'}
						>{src.status}</span
					>
				</div>
				<p class="src-body">{src.body}</p>
				<p class="src-body">{src.body2}</p>
				{#if src.body3}<p class="src-body">{src.body3}</p>{/if}
				{#if src.body4}<p class="src-body">{src.body4}</p>{/if}
				{#if src.body5}<p class="src-body">{src.body5}</p>{/if}
			</div>
			<div class="col tight">
				{#each src.facts as [k, v] (k)}
					<div class="fact">
						<span class="fact-k">{k}</span>
						<span class="fact-v">{v}</span>
					</div>
				{/each}
			</div>
		</div>
	</div>
</section>

<section id="quality" class="band dark">
	<div class="wrap">
		<h2 class="h2 on-dark">Audio quality, scored 0–100</h2>
		<p class="para ink-2 wide mt-sm">
			Every scrobble can carry codec, sample rate, bit depth, DSD rate and delivery format. Tapedeck
			tracks source against delivered, so you know when your FLAC was degraded on the way out. Pick a
			format and a link to see what it scores.
		</p>
		<div class="q-grid">
			<div>
				<div class="eyebrow">Source file</div>
				<div class="pillrow">
					{#each FORMATS as f, i (f.label)}
						<button
							type="button"
							class="pill dark-pill"
							aria-pressed={i === fmtIdx}
							onclick={() => (fmtIdx = i)}
							style:border-color={i === fmtIdx ? 'var(--color-accent)' : '#4a4438'}
							style:background={i === fmtIdx ? 'var(--color-accent)' : 'transparent'}
							style:color={i === fmtIdx ? 'var(--color-neutral-900)' : 'var(--td-ink-2)'}
							>{f.label}</button
						>
					{/each}
				</div>
				<div class="eyebrow spaced">Delivered over</div>
				<div class="pillrow">
					{#each LINKS as l, i (l.label)}
						<button
							type="button"
							class="pill dark-pill"
							aria-pressed={i === linkIdx}
							onclick={() => (linkIdx = i)}
							style:border-color={i === linkIdx ? 'var(--color-accent-2-500)' : '#4a4438'}
							style:background={i === linkIdx ? 'var(--color-accent-2-500)' : 'transparent'}
							style:color={i === linkIdx ? 'var(--color-neutral-900)' : 'var(--td-ink-2)'}
							>{l.label}</button
						>
					{/each}
				</div>
			</div>
			<div class="scorecard">
				<div class="score-head">
					<div class="score-n">{score}</div>
					<div class="score-of">/ 100 delivered</div>
				</div>
				<div class="score-track"><div class="score-fill" style:width="{score}%"></div></div>
				<div class="score-lines">
					<div class="score-line"><span>Source — {fmt.label}</span><span class="push ink">+{fmt.base}</span></div>
					<div class="score-line">
						<span>Delivery — {link.label}</span>
						<span class="push" style:color={link.pen === 0 ? 'var(--td-ink)' : 'var(--color-accent-400)'}
							>{link.pen === 0 ? '±0' : link.pen}</span
						>
					</div>
					<div class="score-line">
						<span>{link.transcode ? 'Marked as degraded' : 'Source quality preserved'}</span>
						<span
							class="push"
							style:color={link.transcode ? 'var(--color-accent-400)' : 'var(--color-accent-2-400)'}
							>{link.transcode ? 'yes' : 'no'}</span
						>
					</div>
				</div>
				<p class="score-note">{link.note}</p>
			</div>
		</div>
		<p class="fine wide mt">
			Hours on each piece of gear are derived from listens rather than accumulated as they arrive, so
			assigning a chain to a device moves the wear for plays you already have. Skips count for nothing
			— crediting a pair of headphones with a full running time for three seconds of audio is not a
			measurement.
		</p>
	</div>
</section>

<section id="analytics" class="band">
	<div class="wrap">
		<h2 class="h2">Seven ways of looking at the same history</h2>
		<div class="grid-260 mt">
			<div class="card elev-sm pad">
				<div class="card-kicker">Statistics</div>
				<div class="card-title">Ranged totals and a personality</div>
				<p class="card-body">
					Top artists, records and tracks side by side, a listening clock in your own timezone,
					language and decade breakdowns, and five explainable axes that name you. All local — no
					external call, and never a percentile against other people.
				</p>
			</div>
			<div class="card elev-sm pad">
				<div class="card-kicker">Top Charts</div>
				<div class="card-title">Timeframe-ranged, honestly bounded</div>
				<p class="card-body">
					"Various Artists" never appears as an artist anywhere: it is a filing convention meaning
					<em>look at the track</em>. The plays still count in every total, so 50 plays and 1 artist
					can both be true.
				</p>
			</div>
			<div class="card elev-sm pad">
				<div class="card-kicker">Reports</div>
				<div class="card-title">Chapters, not one card resized</div>
				<p class="card-body">
					A month gets the full treatment; a week the compact one, because seven days make a thin
					hour-of-day distribution; a year is a bento built around a twelve-month line with the prior
					year behind it. Folded from one pass over the history.
				</p>
			</div>
			<div class="card elev-sm pad">
				<div class="card-kicker">Genre Map</div>
				<div class="card-title">Placed on Every Noise at Once</div>
				<p class="card-body">
					Your listening on Glenn McDonald's map of the genre space, with a taste trajectory over
					time and the regions bordering what you already play. <strong>A placeholder</strong> until
					per-recording features are computed from your real files — by the
					<a href="/plugins/audio-analysis/">Vafthrudnir</a> or by
					<a href="/plugins/audiomuse-ai/">AudioMuse-AI</a>.
				</p>
			</div>
			<div class="card elev-sm pad">
				<div class="card-kicker">Rediscovery</div>
				<div class="card-title">Collections from your own history</div>
				<p class="card-body">
					Forgotten favourites, loved but barely played, one-listen records, seasonal, deep cuts, the
					3 AM club, dusty vinyl, and never heard on a particular pair of headphones. Nothing here
					recommends music you don't own.
				</p>
			</div>
			<div class="card elev-sm pad">
				<div class="card-kicker">Artist dossier</div>
				<div class="card-title">Your history with one of them</div>
				<p class="card-body">
					The day they took off, habit or passing burst, the days and hours you played them, their
					longest unbroken runs, the records you played end to end, and the months they were your
					number one. Every count of theirs comes with the count of all listens over the same
					window — the share always says what it is a share of.
				</p>
			</div>
			<div class="card elev-sm pad">
				<div class="card-kicker">Playlist Lab</div>
				<div class="card-title">Ten dimensions, three ways through</div>
				<p class="card-body">
					Similar songs, a dimensional crawl between seeds, or a rollercoaster along whichever axis
					you pick. A <em>Judge by</em> slider weights genre-space against your own listening, because
					otherwise "similar" drifts toward "played at the same hour".
				</p>
			</div>
		</div>
		<div class="callout">
			<div class="callout-t">A week, a month or a year can be shared as an image, drawn on the server</div>
			<p class="callout-b">
				Story, square or wide — and each period gets its own composition rather than one card
				relabelled. A week draws by-day bars and no genre split, because seven days make a thin one;
				a year draws by-month bars and genre bands instead. The fonts are embedded in the binary and
				nothing is fetched, so the same period produces the same picture from any client, and a phone
				app asks <code>GET /api/v1/reports/image</code> rather than reimplementing a layout that would
				drift from this one.
			</p>
		</div>
	</div>
</section>

<section id="sonic" class="band surface">
	<div class="wrap">
		<span class="eyebrow">Per-recording sound</span>
		<h2 class="h2">The ceiling on that map, and the two ways past it</h2>
		<p class="para wide mt-sm">
			Every Noise places <em>artists</em>. Lifting that needs a coordinate per <em>recording</em>, and
			Tapedeck cannot work one out — it reads what your server reports about a play, never the audio
			itself. Two things can, and they are different trades rather than competitors.
		</p>

		<div class="routes mt">
			<article class="route">
				<div class="route-head">
					<h3 class="route-name">Vafthrudnir</h3>
					<span class="tag route-tag">First-party</span>
				</div>
				<p class="route-body">
					Sits beside your library and decodes the files where the bandwidth already is. Rhythm,
					key, spectrum, structure and dynamics — and an AcoustID fingerprint, because the file is
					open anyway. It finds damaged files and duplicates on the same pass.
				</p>
				<div class="col tight">
					<div class="fact"><span class="fact-k">Method</span><span class="fact-v">Pure DSP — no machine learning</span></div>
					<div class="fact"><span class="fact-k">Runs on</span><span class="fact-v">The hardware Tapedeck already runs on</span></div>
					<div class="fact"><span class="fact-k">Status</span><span class="fact-v">Measuring files today; not yet talking to the deck</span></div>
				</div>
				<a class="route-link" href="/plugins/audio-analysis/">Where it has got to →</a>
			</article>

			<article class="route">
				<div class="route-head">
					<h3 class="route-name">AudioMuse-AI</h3>
					<span class="tag route-tag">Third-party</span>
				</div>
				<p class="route-body">
					Points at your media server and works out how each recording sounds — embeddings, tempo,
					key, energy, mood and six continuous axes.
				</p>
				<div class="col tight">
					<div class="fact"><span class="fact-k">Method</span><span class="fact-v">Learned audio embeddings</span></div>
					<div class="fact"><span class="fact-k">Runs on</span><span class="fact-v">4 cores and 8 GB — a machine of its own</span></div>
					<div class="fact"><span class="fact-k">Status</span><span class="fact-v">Connected, not yet read</span></div>
				</div>
				<a class="route-link" href="/plugins/audiomuse-ai/">What Tapedeck does with it →</a>
			</article>
		</div>

		<div class="today">
			<p class="today-t">
				Tapedeck can talk to AudioMuse-AI today — and what that gives you is a
				<strong>measurement, not a feature.</strong> Nothing reads the vectors yet. What it reports is
				how much of your history could ever be joined to them, in three parts kept separate, because
				one number would flatter itself.
			</p>
			<ol class="steps">
				<li>
					<span class="step-n">1</span>
					<span class="step-b"
						>How much <em>could</em> ever match. A listen joins on a media-server track id, so an
						imported one has nothing to join on — however much gets analysed.</span
					>
				</li>
				<li>
					<span class="step-n">2</span>
					<span class="step-b"
						>How much has been analysed, weighted by plays. A track played fifty times is worth
						fifty of one played once.</span
					>
				</li>
				<li>
					<span class="step-n">3</span>
					<span class="step-b"
						>What share of your listening that sample was, so the figure above is never read as a
						fact about the whole history.</span
					>
				</li>
			</ol>
		</div>
	</div>
</section>

<section id="writing" class="band surface">
	<div class="wrap">
		<h2 class="h2">Writing, loving, and the language a title cannot give</h2>
		<div class="grid-300 mt">
			<div>
				<h3 class="h3">Liner Notes</h3>
				<p class="para sm">
					Markdown kept next to the music, about a track, a release, an artist, or one particular
					playing. Edited in place with every earlier version archived. Rendered and sanitised
					server-side, so shortcode resolution happens in the same pass and notes are safe to display
					anywhere.
				</p>
				<p class="para sm">
					Searchable across both what you wrote and what you wrote it about, filterable by kind,
					sortable by edit, by date written or alphabetically.
				</p>
			</div>
			<div>
				<h3 class="h3">Loved</h3>
				<p class="para sm">
					Every heart in one place — tracks, records <em>and</em> artists, since a love attaches to an
					entity rather than only a song. A recording love mirrors out to Last.fm and ListenBrainz;
					albums and artists stay local because neither service has the concept.
				</p>
				<p class="para sm">
					Loves you already have on those services can be pulled back in from Settings →
					Connections. The star ratings sitting in Plex, Navidrome, Jellyfin or Emby become loves
					from Settings → Ratings, above a threshold you set in five or ten stars, halves or whole.
				</p>
				<p class="para sm">
					Each rating is kept exactly as the server gave it, beside what it was out of, and the
					threshold is applied to the fraction. So four out of five is the same verdict as eight out
					of ten, and a Plex 7 does not clear either. Raising the threshold takes back only the loves
					it made. A love you pressed yourself is outside its reach, and nothing it does is forwarded
					to Last.fm or ListenBrainz.
				</p>
			</div>
			<div>
				<h3 class="h3">Lyrics</h3>
				<p class="para sm">
					Read from your own Plex or Jellyfin first, from LRCLIB after that, and words you type in
					yourself outrank both. They are fetched at all for one reason: script detection settles any
					non-Latin title and gives up on a romanised one. Three outcomes, all real answers — a language by script weight,
					<em>instrumental</em> when the track has no words, or nothing at all for a Latin lyric,
					because guessing French is the mistake the fidelity cards were fixed for.
				</p>
				<p class="para sm">
					Cached outside the backup, never redistributed. A note quotes a line by <em>index</em>,
					never by its words.
				</p>
				<p class="para sm">
					When words are present there is a <strong>lyrics theatre</strong> — current line large, the
					rest falling away, following the clock when they're timed. It exists for the listening you
					can't touch: a side is playing and your hands are on a record.
				</p>
				<p class="para sm">
					Whichever record is held, <em>Other versions</em> lists what else LRCLIB has for the track
					— script, timed or plain, line count against the one held, length against the track — and a
					pick is credited to LRCLIB rather than to you, which a correction you type still is.
				</p>
			</div>
		</div>

		<div class="rom">
			<div>
				<h3 class="h3">Lyrics in letters you read</h3>
				<p class="para sm">
					A song in a script you don't read is words you can't follow along to. So the reader has an
					<strong>Original / Romanized / Both</strong> toggle, and <em>Both</em> sets the Latin
					letters under their own line, word above word. Romanization is written natively in Rust —
					no Python and no subprocess — and produced per line as the lyric was numbered, so a
					<code>[[line:12]]</code> quote still points at line 12.
					There is a <a href="/#romanization">worked example</a> on the home page — six of the
					twelve, every phrase in it taken from the romanizer's own tests.
				</p>
				<p class="para sm">
					<strong>Twelve languages, not every language.</strong> Korean, Japanese and Chinese; Hindi,
					Bengali, Punjabi, Gujarati, Tamil, Telugu, Kannada and Malayalam; Russian. Arabic, Hebrew,
					Thai, Greek and the Cyrillic of Russian's neighbours are left as they were written — a
					Ukrainian or Serbian line read with Russian's rules would be wrong in a way you couldn't
					see, so it isn't read at all.
				</p>
				<p class="para sm">
					It is read <em>as sung</em> where the rules allow: Korean takes Revised Romanization after
					the standard pronunciation rules, with liaison and assimilation applied, and Tamil voicing
					and Hindi schwa deletion are in the readable style. Russian is spelled as written rather
					than as sung, because reading it as sung needs the stress, which is a dictionary and not a
					rule.
				</p>
			</div>
			<div class="col tight">
				<div class="card elev-sm pad-sm">
					<div class="card-kicker">Two styles, your choice</div>
					<div class="card-title">Readable, or strict</div>
					<p class="card-body">
						Indian scripts: ISO 15919 exactly, or lyric-site spelling. Russian: Wikipedia's spelling,
						or ISO 9 — one Latin letter per Cyrillic one. Japanese macrons are their own switch, and
						the choice sits in Settings.
					</p>
				</div>
				<div class="card elev-sm pad-sm">
					<div class="card-kicker">A romanised lyric in your own files</div>
					<div class="card-title">Keep the original beside it</div>
					<p class="card-body">
						Tags that hold a romanised lyric can keep LRCLIB's own-script record as a companion, and
						it is used only while the two line up — same line count, cues within two seconds. There
						is nothing to romanize from Latin letters; the companion is what gets romanized.
					</p>
				</div>
				<div class="card elev-sm pad-sm">
					<div class="card-kicker">Shipped in the binary</div>
					<div class="card-title">The dictionaries cost size</div>
					<p class="card-body">
						Japanese and Chinese need a tokeniser and a dictionary each: about 72 MB of binary, and
						roughly 20 MB resident while in use — measured on a Pi 5. Built without them, kana is
						still romanized and ideographs are left as written.
					</p>
				</div>
			</div>
		</div>

		<div class="rom-foot">
			<h3 class="h3">Where the line actually is</h3>
			<p class="para wide">
				A timed lyric is only as good as the playhead under it, and a polled source reports its
				position late rather than continuously — Plexamp updates its own every ~15.6 seconds and
				repeats the last number in between. Tapedeck now works in milliseconds, treats a report
				that is merely stale as its own age rather than as a seek, and glides a correction instead
				of snapping backwards. The browser's clock runs off the frame timer from an anchor and
				re-anchors over at least four seconds.
			</p>
			<p class="para wide">
				And where a client reports no position at all — a ListenBrainz <code>playing_now</code>
				carries none — the ribbon is a <strong>scrubber</strong>: drag it to a moment, press play
				and the lines run on their own cues from there. That clock is labelled
				<em>Your clock</em> and estimates nothing. On a track the deck can actually measure,
				dragging is steering, and <em>Follow the deck</em> hands it back.
			</p>
		</div>
	</div>
</section>

<section id="moving" class="band">
	<div class="wrap">
		<h2 class="h2">Bringing a history in, and taking it away</h2>
		<div class="scroll-x mt">
			<table class="table wide-table">
				<thead>
					<tr><th>Format</th><th>What comes across</th><th>What it costs</th></tr>
				</thead>
				<tbody>
					<tr>
						<td>ListenBrainz export <code>.zip</code></td>
						<td>Listens and loved tracks, with MusicBrainz IDs and cover-art references already in it</td>
						<td><span class="tag tag-accent-2">No lookups at all</span></td>
					</tr>
					<tr>
						<td>Spotify extended history <code>.zip</code></td>
						<td>
							Re-anchored to when tracks <em>started</em>, durations recovered for ~93% of rows, skips
							judged by your own threshold
						</td>
						<td><span class="tag tag-accent">Real enrichment work</span></td>
					</tr>
					<tr>
						<td>Last.fm / ListenBrainz by username</td>
						<td>Public listens, pulled and deduplicated</td>
						<td><span class="tag tag-neutral">Background job</span></td>
					</tr>
					<tr>
						<td>Rockbox <code>.scrobbler.log</code></td>
						<td>
							Track numbers, lengths, any MusicBrainz IDs the player recorded; skips kept but never
							counted
						</td>
						<td><span class="tag tag-neutral">Asks the device's timezone</span></td>
					</tr>
					<tr>
						<td><code>.json</code> / <code>.jsonl</code> / <code>.csv</code></td>
						<td>Whatever the file carries, validated on the same path a live client takes</td>
						<td><span class="tag tag-neutral">Background job</span></td>
					</tr>
					<tr>
						<td>One pasted listen</td>
						<td>A ListenBrainz-shaped body, on the Import screen</td>
						<td><span class="tag tag-neutral">Instant</span></td>
					</tr>
				</tbody>
			</table>
		</div>
		<div class="grid-280 mt">
			<div class="card elev-sm">
				<div class="card-title">Export</div>
				<p class="card-body">
					Your entire history as JSON or CSV, and a consistent <code>VACUUM INTO</code> backup of the
					whole database — safe to take while running.
				</p>
			</div>
			<div class="card elev-sm">
				<div class="card-title">Notes as Markdown</div>
				<p class="card-body">
					One file per note with YAML frontmatter, or a single document. Drop it in an Obsidian or
					Logseq vault and <code>[[track:…]]</code> arrives as working wikilinks.
				</p>
			</div>
			<div class="card elev-sm">
				<div class="card-title">Imports never re-forward</div>
				<p class="card-body">
					Stored as imports, so a backfill of old history is never pushed onward onto a permanent
					public record.
				</p>
			</div>
			<div class="card elev-sm">
				<div class="card-title">The Spotify pair, found and undone</div>
				<p class="card-body">
					Import a Spotify export <em>and</em> a ListenBrainz archive that ListenBrainz had itself
					filled from Spotify, and most of those plays are in twice — one stamped at the end of the
					track, one at the start, a whole play apart. New imports no longer do it. For the ones
					earlier imports left, there is a preview that changes nothing and a removal that must
					match it exactly: if the history moved in between, you get a 409 and the current count
					rather than a deletion of something you were not shown.
				</p>
			</div>
		</div>
	</div>
</section>

<section id="reliability" class="band surface">
	<div class="wrap">
		<h2 class="h2">Trusted as a system of record</h2>
		<div class="grid-280 mt">
			{#each RELIABILITY as r (r.title)}
				<div class="card elev-sm pad-sm">
					<div class="card-title">{r.title}</div>
					<p class="card-body">{r.body}</p>
				</div>
			{/each}
		</div>
		<div class="grid-300 mt-lg">
			<div>
				<h3 class="h3">Token scopes, none implying another</h3>
				<table class="table mt-sm">
					<thead>
						<tr><th>Scope</th><th>What it allows</th></tr>
					</thead>
					<tbody>
						<tr><td><code>submit</code></td><td>Submit listens, and read the threshold they are judged by. Nothing else — what every scrobble client holds</td></tr>
						<tr><td><code>read</code></td><td>History, stats, charts, search, reports, sessions, Rediscovery, album and artist pages, loves, notes, lyrics, now-playing, chains, gear, the shelf, saved playlists, the Crate, the genre map</td></tr>
						<tr><td><code>write</code></td><td>Loves, notes, editing or deleting a listen, and the shelf: barcode lookups, adding and editing a record, uploading its scans, running times, playing a side</td></tr>
						<tr><td><code>all</code></td><td>read + write</td></tr>
					</tbody>
				</table>
				<p class="para sm mt-sm">
					<code>submit</code> deliberately does not imply <code>read</code>: a token on a phone that
					gets lost must not be able to read the history it is appending to. A valid token missing a
					scope gets <strong>403, not 401</strong> — a 401 would send a client into a refresh loop it
					cannot win.
				</p>
			</div>
			<div>
				<h3 class="h3">Permanently session-only</h3>
				<p class="para sm">
					Whatever scopes a token carries: everything under <code>/admin/</code>, plus sources,
					service connections, Discogs settings, export and backup, the metadata sanitiser, the
					enrichment jobs, and clearing every listen — the one operation a lost phone could make
					unrecoverable. Removing a record from the shelf, or one of its scans, stays session-only
					for the same reason: uploaded scans are not in the backup, so a deleted one is gone.
				</p>
				<h3 class="h3 mt-lg">One spec, served by the binary</h3>
				<p class="para sm">
					The whole API is in <code>openapi.yaml</code>, served unauthenticated at
					<code>/api/openapi.yaml</code> by every running instance — so it describes <em>that</em>
					instance at <em>that</em> version. It is generated from the handlers' own Rust types with
					utoipa, so a schema is what the server actually serialises rather than a description of it.
					A drift test walks every route in both directions, and others check each operation's
					documented auth against what its handler accepts, so the build fails rather than sending
					you to an endpoint that 404s.
				</p>
			</div>
		</div>
	</div>
</section>

<section id="tested" class="band">
	<div class="wrap">
		<h2 class="h2">And every one of these claims is tested</h2>
		<p class="para wide mt-sm">
			Four real media servers — Jellyfin 12.4, Emby 4.10.2, Plex 1.43.5 and Navidrome 0.64.2 —
			stand in a lab with two people playing music on each, and every release plays through all
			four before it goes out. Both database backends run the whole end-to-end suite separately,
			because they are separate builds and the bugs that matter live in only one of them.
		</p>
		<p class="para wide">
			It is also where most of what is written above was corrected. A server that rejects the
			authorization header its own previous version accepted, bitrates stored a thousand times too
			large, a listen counting while the player sat paused: none of that is exotic, and none of it
			was visible until something real was on the other end.
		</p>
		<div class="btn-row mt">
			<a class="btn btn-secondary" href="/quality/">How it's tested</a>
			<a class="btn btn-secondary" href="/quality/#limits">And what that misses</a>
		</div>
	</div>
</section>

<section class="band dark cta">
	<div class="wrap center">
		<h2 class="h2 on-dark">Read the deep dives</h2>
		<div class="btn-row center mt">
			<a class="btn accent-btn" href="/shelf/">The Shelf</a>
			<a class="btn outline-btn" href="/patch/">Patch</a>
			<a class="btn outline-btn" href="https://docs.tapedeck.cc/" target="_blank" rel="noopener">Docs &amp; API</a>
		</div>
	</div>
</section>

<style>
	.jump {
		margin-top: 32px;
		gap: 10px;
	}
	.mt {
		margin-top: 26px;
	}
	.mt-sm {
		margin-top: 14px;
	}
	.mt-lg {
		margin-top: 34px;
	}
	.col {
		display: flex;
		flex-direction: column;
		gap: 14px;
	}
	.col.tight {
		gap: 10px;
	}
	.pad {
		padding: 26px;
	}
	.pad-sm {
		padding: 24px;
	}
	.center {
		text-align: center;
	}
	code {
		font-size: 0.9em;
		background: var(--color-neutral-200);
		padding: 2px 7px;
		border-radius: var(--radius-sm);
	}
	.band.dark code {
		background: #332f27;
	}

	/* sources */
	.src-split {
		margin-top: 22px;
		display: grid;
		grid-template-columns: minmax(0, 1.4fr) minmax(0, 1fr);
		gap: 22px;
		align-items: start;
	}
	.src-panel {
		padding: 30px 34px;
		border-radius: var(--radius-lg);
		background: var(--color-surface);
	}
	.src-head {
		display: flex;
		align-items: center;
		gap: 10px;
		flex-wrap: wrap;
	}
	.src-name {
		font-size: 27px;
		margin: 0;
	}
	.src-body {
		margin-top: 12px;
		font-size: 16.5px;
		color: var(--color-neutral-700);
		text-wrap: pretty;
	}
	.fact {
		display: flex;
		gap: 14px;
		padding: 13px 18px;
		border-radius: var(--radius-md);
		background: var(--color-neutral-100);
		border: 1px solid var(--color-divider);
	}
	.fact-k {
		font-size: 12px;
		color: var(--color-neutral-600);
		min-width: 104px;
	}
	.fact-v {
		font-size: 13.5px;
	}

	/* per-recording sound — two routes, side by side so the trade is the
	   first thing read rather than a paragraph you have to hold in your head */
	.routes {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(320px, 1fr));
		gap: 22px;
	}
	.route {
		display: flex;
		flex-direction: column;
		gap: 14px;
		padding: 26px;
		border-radius: var(--radius-lg);
		background: var(--color-bg);
		border: 1px solid var(--color-divider);
	}
	.route-head {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 12px;
	}
	.route-name {
		font-family: var(--font-heading);
		font-weight: var(--font-heading-weight);
		font-size: 23px;
		margin: 0;
	}
	/* First-party / third-party is a category, not a status. Both neutral: the
	   accent-2 ramp means "shipped" everywhere else on the site, and borrowing
	   it here would read as a verdict on one of the two. */
	.route-tag {
		background: var(--color-neutral-200);
		color: var(--color-neutral-800);
		flex: none;
	}
	.route-body {
		margin: 0;
		font-size: 15px;
		color: var(--color-neutral-700);
		text-wrap: pretty;
	}
	.route-link {
		margin-top: auto;
		font-size: 14px;
		text-decoration: none;
	}
	.today {
		margin-top: 22px;
		padding: 26px 30px;
		border-radius: var(--radius-lg);
		background: var(--color-bg);
		border: 1px solid var(--color-divider);
		border-left: 3px solid var(--color-accent);
	}
	.today-t {
		margin: 0;
		font-size: 15.5px;
		color: var(--color-neutral-700);
		max-width: 80ch;
		text-wrap: pretty;
	}
	.steps {
		list-style: none;
		counter-reset: none;
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
		gap: 16px;
		margin: 20px 0 0;
		padding: 0;
	}
	.steps li {
		display: flex;
		gap: 11px;
		align-items: flex-start;
	}
	.step-n {
		flex: none;
		display: grid;
		place-items: center;
		width: 23px;
		height: 23px;
		border-radius: 999px;
		background: var(--color-accent-200);
		color: var(--color-accent-800);
		font-size: 12px;
		font-weight: 600;
	}
	.step-b {
		font-size: 14px;
		color: var(--color-neutral-700);
		text-wrap: pretty;
	}

	/* quality */
	.q-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
		gap: 26px;
		margin-top: 34px;
		align-items: start;
	}
	.eyebrow.spaced {
		margin-top: 24px;
	}
	.q-grid .eyebrow {
		margin-bottom: 10px;
	}
	.dark-pill {
		color: var(--td-ink-2);
	}
	.scorecard {
		padding: 30px;
		border-radius: var(--radius-lg);
		background: #2a2721;
		border: 1px solid #3f3a31;
	}
	.score-head {
		display: flex;
		align-items: baseline;
		gap: 12px;
	}
	.score-n {
		font-family: var(--font-heading);
		font-size: 62px;
		line-height: 1;
		color: var(--color-accent-300);
	}
	.score-of {
		font-size: 14px;
		color: var(--color-neutral-400);
	}
	.score-track {
		height: 8px;
		border-radius: 999px;
		background: #3a352c;
		margin-top: 16px;
		overflow: hidden;
	}
	.score-fill {
		height: 100%;
		background: var(--color-accent);
	}
	.score-lines {
		margin-top: 20px;
		display: flex;
		flex-direction: column;
		gap: 8px;
	}
	.score-line {
		display: flex;
		font-size: 13.5px;
		color: var(--td-ink-2);
	}
	.score-note {
		margin: 20px 0 0;
		font-size: 12.5px;
		color: var(--color-neutral-500);
	}

	/* analytics callout */
	/* A note about everything above it, so it reads as an aside rather than a
	   seventh card that got the wrong colour — same surface as the grid, with
	   an accent edge doing the work a second hue used to do. */
	.callout {
		margin-top: 22px;
		padding: 26px 30px;
		border-radius: var(--radius-lg);
		background: var(--color-surface);
		border: 1px solid var(--color-divider);
		border-left: 3px solid var(--color-accent);
	}
	.callout-t {
		font-family: var(--font-heading);
		font-size: 20px;
		color: var(--color-text);
	}
	.callout-b {
		margin: 8px 0 0;
		font-size: 15px;
		color: var(--color-neutral-700);
		max-width: 78ch;
		text-wrap: pretty;
	}

	.wide-table {
		min-width: 640px;
	}

	@media (max-width: 860px) {
		.src-split {
			grid-template-columns: minmax(0, 1fr);
		}
	}
	/* ── romanization ────────────────────── */
	.rom {
		display: grid;
		grid-template-columns: 1.35fr 1fr;
		gap: 34px;
		margin-top: 38px;
		padding-top: 32px;
		border-top: 1px solid var(--color-divider);
	}
	.rom-foot {
		margin-top: 32px;
		padding-top: 32px;
		border-top: 1px solid var(--color-divider);
	}
	@media (max-width: 900px) {
		.rom {
			grid-template-columns: 1fr;
			gap: 26px;
		}
	}
</style>
