<script>
	import { onMount } from 'svelte';

	/* A mock of the dashboard deck. Each track went through a different chain, so
	   pressing Next shows the point of the thing without a paragraph about it.
	   Sample data only. Scores follow the app: delivery, not resolution. */
	const TRACKS = [
		{
			title: 'Teardrop', artist: 'Massive Attack', album: 'Mezzanine', dur: 330, src: 'fooyin · desktop',
			codec: 'FLAC 24/96', score: '100', chain: 'Desk',
			steps: [['Source', 'fooyin'], ['DAC', 'Schiit Mimir'], ['Amp', 'Schiit Midgaard'], ['Headphones', 'HD 650']]
		},
		{
			title: 'Xtal', artist: 'Aphex Twin', album: 'Selected Ambient Works 85–92', dur: 291, src: 'Pano Scrobbler · phone',
			codec: 'FLAC → SBC', score: '50', chain: 'Walk home',
			steps: [['Source', 'Phone'], ['Link', 'Bluetooth SBC'], ['Headphones', 'Earbuds']]
		},
		{
			title: 'The Sound of Silence', artist: 'Simon & Garfunkel', album: 'Wednesday Morning, 3 A.M.', dur: 185, src: 'The Shelf · side B',
			codec: 'Vinyl', score: 'not scored', chain: 'Living room',
			steps: [['Source', 'Turntable'], ['Phono', 'Phono stage'], ['Speakers', 'Bookshelf pair']]
		}
	];

	const mmss = (s) => Math.floor(s / 60) + ':' + String(Math.floor(s % 60)).padStart(2, '0');

	let playing = $state(false);
	let idx = $state(0);
	let elapsed = $state(74);
	const track = $derived(TRACKS[idx]);

	function next() {
		idx = (idx + 1) % TRACKS.length;
		elapsed = 0;
	}

	onMount(() => {
		const timer = setInterval(() => {
			if (!playing) return;
			if (elapsed + 1 >= track.dur) next();
			else elapsed += 1;
		}, 1000);
		return () => clearInterval(timer);
	});

	const bars = $derived(
		Array.from({ length: 12 }, (_, i) => {
			const v = playing ? 0.35 + 0.65 * Math.abs(Math.sin(elapsed * 0.9 + i * 1.7)) * (1 - i * 0.03) : 0.12;
			return { h: Math.round(v * 26) + 'px', c: i % 3 === 2 ? 'var(--color-accent-2-400)' : 'var(--color-accent-500)' };
		})
	);
</script>

<div class="deck">
	<div class="deck-top">
		<span class="lamp" style:background={playing ? 'var(--color-accent-400)' : 'var(--color-neutral-600)'}></span>
		<span class="deck-state">{playing ? 'Now playing' : 'Deck idle'}</span>
		<span class="deck-src">{track.src}</span>
	</div>

	<div class="cassette-grid">
		<div class="shell">
			<div class="label"><div class="lline"></div><div class="lline short"></div></div>
			<div class="well">
				<div class="tape-span"></div>
				{#each [0, 1] as reel (reel)}
					<div class="reel" style:animation-play-state={playing ? 'running' : 'paused'}>
						<svg viewBox="0 0 100 100" width="70" height="70" fill="none" stroke="#f9f4ed" stroke-width="4.5" stroke-linecap="round" aria-hidden="true">
							<circle cx="50" cy="50" r="43" /><circle cx="50" cy="50" r="14" />
							<path d="M50 30V7M67 40l20-11M67 60l20 11M50 70v23M33 60L13 71M33 40L13 29" />
						</svg>
					</div>
				{/each}
			</div>
		</div>
		<div class="np">
			<div class="np-title">{track.title}</div>
			<div class="np-meta">{track.artist} — {track.album}</div>
			<div class="np-row">
				<span class="tag codec">{track.codec}</span>
				<div class="meters">
					{#each bars as b, i (i)}<span style:background={b.c} style:height={b.h}></span>{/each}
				</div>
			</div>
		</div>
	</div>

	<div class="progress-row">
		<span class="tick">{mmss(elapsed)}</span>
		<div class="track"><div class="fill" style:width={(elapsed / track.dur) * 100 + '%'}></div></div>
		<span class="tick right">{mmss(track.dur)}</span>
	</div>

	<div class="deck-btns">
		<button type="button" class="deck-go" onclick={() => (playing = !playing)}>{playing ? 'Pause' : 'Play'}</button>
		<button type="button" class="deck-next" onclick={next}>Next track</button>
	</div>

	<div class="chain-block">
		<div class="chain-head">
			<span class="eyebrow-d">Played through</span>
			<span class="tag chain-tag">{track.chain}</span>
			<span class="score">Delivery <strong>{track.score}</strong></span>
		</div>
		<div class="chain-steps">
			{#each track.steps as [kind, name] (kind)}
				<div class="step"><div class="step-kind">{kind}</div><div class="step-name">{name}</div></div>
			{/each}
		</div>
	</div>
</div>

<style>
	/* ── the deck ─────────────────────────────────────── */
	.deck {
		border-radius: var(--radius-lg);
		padding: 26px;
		background: var(--color-neutral-900);
		box-shadow: var(--shadow-lg);
		color: var(--td-ink);
	}
	.deck-top {
		display: flex;
		align-items: center;
		gap: 10px;
		margin-bottom: 18px;
	}
	.lamp {
		width: 8px;
		height: 8px;
		border-radius: 50%;
	}
	.deck-state {
		font-size: 11px;
		letter-spacing: 0.14em;
		text-transform: uppercase;
		color: var(--color-neutral-400);
	}
	.deck-src {
		margin-left: auto;
		font-size: 11px;
		letter-spacing: 0.1em;
		text-transform: uppercase;
		color: var(--color-neutral-500);
	}
	.cassette-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(min(200px, 100%), 1fr));
		gap: 22px;
		align-items: start;
	}
	.shell {
		border-radius: var(--radius-md);
		padding: 13px;
		background: #211f1a;
		border: 1.5px solid var(--color-accent-600);
	}
	.label {
		border-radius: var(--radius-md);
		padding: 15px 13px;
		background: #f5ead8;
		display: flex;
		flex-direction: column;
		gap: 7px;
	}
	.lline {
		height: 3px;
		border-radius: 999px;
		background: var(--color-accent-500);
	}
	.lline.short {
		width: 70%;
		background: var(--color-accent-2-500);
	}
	.well {
		position: relative;
		margin-top: 13px;
		border-radius: var(--radius-md);
		padding: 18px 14px;
		background: #191712;
		display: flex;
		align-items: center;
		justify-content: center;
		gap: 14px;
	}
	.tape-span {
		position: absolute;
		left: 50%;
		top: 50%;
		transform: translate(-50%, -50%);
		width: 66px;
		height: 14px;
		background: #332f27;
	}
	.reel {
		position: relative;
		width: 70px;
		height: 70px;
		animation: td-spin 2.4s linear infinite;
	}
	.np-title {
		font-family: var(--font-heading);
		font-size: 29px;
		line-height: 1.08;
		color: var(--td-ink);
	}
	.np-meta {
		font-size: 15px;
		color: var(--td-ink-2);
		margin-top: 6px;
	}
	.np-row {
		display: flex;
		align-items: center;
		gap: 12px;
		margin-top: 16px;
	}
	.codec {
		background: var(--color-accent-2-800);
		color: var(--color-accent-2-100);
		font-size: 11px;
	}
	.meters {
		display: flex;
		align-items: flex-end;
		gap: 3px;
		height: 26px;
	}
	.meters span {
		width: 4px;
		border-radius: 2px;
	}
	.progress-row {
		display: flex;
		align-items: center;
		gap: 12px;
		margin-top: 18px;
	}
	.tick {
		font-size: 11px;
		font-variant-numeric: tabular-nums;
		color: var(--color-neutral-400);
		min-width: 38px;
	}
	.tick.right {
		text-align: right;
	}
	.track {
		flex: 1;
		height: 5px;
		border-radius: 999px;
		background: #3a352c;
		overflow: hidden;
	}
	.fill {
		height: 100%;
		border-radius: 999px;
		background: var(--color-accent);
	}
	.deck-btns {
		display: flex;
		gap: 10px;
		margin-top: 16px;
	}
	.deck-go {
		flex: 1;
		cursor: pointer;
		font-family: var(--font-heading);
		font-size: 14px;
		padding: 11px;
		border-radius: var(--radius-md);
		border: none;
		background: var(--color-accent);
		color: var(--color-neutral-900);
	}
	.deck-go:hover {
		background: var(--color-accent-400);
	}
	.deck-next {
		cursor: pointer;
		font: inherit;
		font-size: 13px;
		padding: 11px 18px;
		border-radius: var(--radius-md);
		border: 1px solid #4a4438;
		background: transparent;
		color: var(--td-ink-2);
	}
	.deck-next:hover {
		background: #332f27;
	}
	.chain-block {
		margin-top: 22px;
		padding-top: 20px;
		border-top: 1px solid #3a352c;
	}
	.chain-head {
		display: flex;
		align-items: center;
		gap: 8px;
		margin-bottom: 14px;
		flex-wrap: wrap;
	}
	.eyebrow-d {
		font-size: 10px;
		letter-spacing: 0.14em;
		text-transform: uppercase;
		color: var(--color-neutral-500);
	}
	.chain-tag {
		background: var(--color-accent-2-800);
		color: var(--color-accent-2-200);
		font-size: 10px;
	}
	.chain-steps {
		display: flex;
		flex-wrap: wrap;
		align-items: stretch;
		gap: 6px;
	}
	.step {
		flex: 1;
		min-width: 96px;
		padding: 10px 12px;
		border-radius: var(--radius-md);
		border: 1px solid #4a4438;
	}
	.step-kind {
		font-size: 9px;
		letter-spacing: 0.12em;
		text-transform: uppercase;
		color: var(--color-neutral-500);
	}
	.step-name {
		font-size: 13px;
		color: var(--td-ink);
		margin-top: 3px;
	}


	.np {
		min-height: 150px;
	}
	.step {
		background: #332f27;
	}
	.score {
		margin-left: auto;
		font-size: 12px;
		color: var(--color-neutral-400);
	}
	.score strong {
		color: var(--color-accent-300);
	}
</style>
