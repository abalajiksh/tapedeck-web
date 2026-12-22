<script>
	import Join from '$lib/Join.svelte';

	const REEL = [
		{ initial: 'M', who: '@mira', when: 'now', track: 'Teardrop', artist: 'Massive Attack', bg: 'var(--color-accent-300)' },
		{ initial: 'A', who: '@ash', when: '4 min', track: 'Ageispolis', artist: 'Aphex Twin', bg: 'var(--color-accent-2-300)' },
		{ initial: 'J', who: '@jo', when: '22 min', track: 'Bookends Theme', artist: 'Simon & Garfunkel', bg: 'var(--td-ink-2)' },
		{ initial: 'M', who: '@mira', when: '38 min', track: 'Angel', artist: 'Massive Attack', bg: 'var(--color-accent-300)' },
		{ initial: 'R', who: '@rune', when: '1 h', track: 'Rue the Whirl', artist: 'Boards of Canada', bg: 'var(--color-accent-2-400)' },
		{ initial: 'A', who: '@ash', when: '2 h', track: 'Xtal', artist: 'Aphex Twin', bg: 'var(--color-accent-2-300)' }
	];

	let chainShared = $state(false);
	let deckOpen = $state(false);

	const switches = $derived([
		{
			on: chainShared,
			title: 'Share a chain',
			body: 'Patched decks see what you play on it.',
			toggle: () => (chainShared = !chainShared)
		},
		{
			on: deckOpen,
			title: 'Open your deck',
			body: 'Patched decks see everything you play.',
			toggle: () => (deckOpen = !deckOpen)
		}
	]);

	const verdict = $derived(
		deckOpen
			? 'Decks you approved see all your listening.'
			: chainShared
				? 'Decks you approved see only what you play on that chain.'
				: 'Nobody sees anything. This is how it starts.'
	);
</script>

<svelte:head>
	<title>Patch — Tapedeck</title>
	<meta
		name="description"
		content="Share one Tapedeck with your household: see each other's listening once you both agree, pass records on, and listen together."
	/>
</svelte:head>

<header class="page-head">
	<div class="wrap">
		<a class="back" href="/features/">Features</a>
		<h1>Share a deck with your household.</h1>
		<p class="lede">
			Everyone has their own history. Patch lets you see each other’s, once you both say yes.
		</p>
	</div>
</header>

<section class="band top-flush">
	<div class="wrap reel-split">
		<div class="reel">
			<div class="reel-head">
				<span class="reel-title">The Reel</span>
				<span class="reel-sub">4 decks patched · your instance</span>
			</div>
			<div class="reel-list">
				{#each REEL as r, i (i)}
					<div class="reel-row">
						<span class="avatar" style:background={r.bg}>{r.initial}</span>
						<span class="reel-track">
							<span class="rt-name">{r.track}</span>
							<span class="rt-artist">{r.artist}</span>
						</span>
						<span class="reel-when">{r.who}<br />{r.when}</span>
					</div>
				{/each}
			</div>
		</div>

		<div>
			<div class="switches-card">
				<div class="switches-h">You choose what they see</div>
				<div class="switches">
					{#each switches as s (s.title)}
						<button
							type="button"
							class="switch"
							role="switch"
							aria-checked={s.on}
							onclick={s.toggle}
							style:background={s.on ? 'var(--color-accent-2-100)' : 'var(--color-neutral-100)'}
							style:border-color={s.on ? 'var(--td-tint-2-edge)' : 'var(--color-divider)'}
						>
							<span
								class="sw-track"
								style:background={s.on ? 'var(--color-accent-2-600)' : 'var(--color-neutral-400)'}
							>
								<span class="sw-knob" style:left={s.on ? '17px' : '3px'}></span>
							</span>
							<span>
								<span class="sw-title">{s.title}</span>
								<span class="sw-body">{s.body}</span>
							</span>
						</button>
					{/each}
				</div>
				<div class="verdict">{verdict}</div>
			</div>
		</div>
	</div>
</section>

<section class="band surface">
	<div class="wrap grid-300">
		<div>
			<h2 class="h3">Dub a record</h2>
			<p class="para sm">Pass one on with a note. It lands in their Crate, never in their history.</p>
		</div>
		<div>
			<h2 class="h3">Listen together</h2>
			<p class="para sm">A Shared Spool logs the evening for both of you. Each of you accepts your own plays.</p>
		</div>
		<div>
			<h2 class="h3">One server, for now</h2>
			<p class="para sm">Patch works between people on the same Tapedeck. Following other servers is planned.</p>
		</div>
	</div>
</section>

<Join />

<style>
	.back {
		font-size: 15px;
		text-decoration: none;
	}
	h1 {
		font-size: clamp(40px, 4.8vw, 66px);
		letter-spacing: -0.03em;
		line-height: 1.03;
		margin: 18px 0 0;
		max-width: 16ch;
	}
	.lede {
		max-width: 58ch;
	}
	.band.top-flush {
		padding-top: 0;
		padding-bottom: 72px;
	}

	/* ── the reel ─────────────────────────────────────── */
	.reel-split {
		display: grid;
		grid-template-columns: minmax(0, 1.2fr) minmax(0, 1fr);
		gap: 26px;
		align-items: start;
	}
	.reel {
		border-radius: var(--radius-lg);
		padding: 26px 28px;
		background: var(--color-neutral-900);
		color: var(--td-ink);
	}
	.reel-head {
		display: flex;
		align-items: center;
		gap: 10px;
		margin-bottom: 18px;
		flex-wrap: wrap;
	}
	.reel-title {
		font-family: var(--font-heading);
		font-size: 20px;
		color: var(--td-ink);
	}
	.reel-sub {
		font-size: 12px;
		color: var(--color-neutral-500);
	}
	.reel-list {
		display: flex;
		flex-direction: column;
		gap: 8px;
	}
	.reel-row {
		display: flex;
		align-items: center;
		gap: 14px;
		padding: 12px 14px;
		border-radius: var(--radius-md);
		background: #2a2721;
	}
	.avatar {
		display: grid;
		place-items: center;
		flex: none;
		width: 36px;
		height: 36px;
		border-radius: 50%;
		color: var(--color-neutral-900);
		font-family: var(--font-heading);
		font-size: 15px;
	}
	.reel-track {
		min-width: 0;
		flex: 1;
	}
	.rt-name {
		display: block;
		font-size: 14.5px;
		color: var(--td-ink);
	}
	.rt-artist {
		display: block;
		font-size: 12px;
		color: var(--color-accent-300);
	}
	.reel-when {
		font-size: 11px;
		color: var(--color-neutral-500);
		text-align: right;
	}

	/* ── the two switches ─────────────────────────────── */
	.switches-card {
		padding: 24px 26px;
		border-radius: var(--radius-lg);
		background: var(--color-surface);
	}
	.switches-h {
		font-family: var(--font-heading);
		font-size: 21px;
		margin-top: 4px;
	}
	.switches {
		display: flex;
		flex-direction: column;
		gap: 10px;
		margin-top: 16px;
	}
	.switch {
		display: flex;
		gap: 14px;
		align-items: flex-start;
		cursor: pointer;
		font: inherit;
		text-align: left;
		padding: 14px 16px;
		border-radius: var(--radius-md);
		border: 1px solid var(--color-divider);
		color: inherit;
	}
	.sw-track {
		flex: none;
		margin-top: 3px;
		width: 34px;
		height: 20px;
		border-radius: 999px;
		position: relative;
	}
	.sw-knob {
		position: absolute;
		top: 3px;
		width: 14px;
		height: 14px;
		border-radius: 50%;
		background: var(--color-bg);
	}
	.sw-title {
		display: block;
		font-family: var(--font-heading);
		font-size: 16px;
	}
	.sw-body {
		display: block;
		font-size: 13px;
		color: var(--color-neutral-700);
		margin-top: 3px;
	}
	.verdict {
		margin-top: 16px;
		padding: 14px 16px;
		border-radius: var(--radius-md);
		background: var(--td-band-2);
		font-size: 13.5px;
		color: var(--td-band-2-ink);
	}

	@media (max-width: 860px) {
		.reel-split {
			grid-template-columns: minmax(0, 1fr);
		}
	}
</style>
