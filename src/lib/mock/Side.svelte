<script>
	import { onMount } from 'svelte';

	/* Playing a side: one listen per track, a skip kept but not counted. Runs
	   60x faster than the real clock so there is something to watch. */
	const SIDE = [['A1', 'Xtal', 291], ['A2', 'Tha', 541], ['A3', 'Pulsewidth', 227], ['A4', 'Ageispolis', 321]];
	const TOTAL = SIDE.reduce((a, t) => a + t[2], 0);
	const ends = SIDE.map((_, i) => SIDE.slice(0, i + 1).reduce((a, t) => a + t[2], 0));
	const mmss = (s) => Math.floor(s / 60) + ':' + String(Math.floor(s % 60)).padStart(2, '0');

	let playing = $state(false);
	let at = $state(0);
	let skipped = $state([]);
	const now = $derived(ends.findIndex((e) => at < e));
	const done = $derived(at >= TOTAL);

	const status = (i) =>
		skipped.includes(i) ? 'skipped, not counted' : at >= ends[i] ? 'logged' : i === now && at > 0 ? 'playing' : '';

	function toggle() {
		if (done) {
			at = 0;
			skipped = [];
		}
		playing = !playing;
	}
	function skip() {
		if (done) return;
		skipped = [...skipped, now];
		at = ends[now];
		if (at >= TOTAL) playing = false;
	}

	onMount(() => {
		const t = setInterval(() => {
			if (!playing) return;
			at = Math.min(TOTAL, at + 6);
			if (at >= TOTAL) playing = false;
		}, 100);
		return () => clearInterval(t);
	});
</script>

<div class="panel">
	<div class="head">
		<div class="platter" style:animation-play-state={playing ? 'running' : 'paused'}><span></span></div>
		<div>
			<div class="eyebrow">Side A · vinyl</div>
			<div class="title">Selected Ambient Works 85–92</div>
			<div class="artist">Aphex Twin</div>
		</div>
	</div>
	<ul>
		{#each SIDE as [no, title, len], i (no)}
			<li class:now={i === now && at > 0} class:off={skipped.includes(i)}>
				<span class="no">{no}</span><span class="t">{title}</span>
				<span class="s">{status(i)}</span><span class="len">{mmss(len)}</span>
			</li>
		{/each}
	</ul>
	<div class="btns">
		<button type="button" class="go" onclick={toggle}>{playing ? 'Lift the needle' : done ? 'Play it again' : 'Drop the needle'}</button>
		<button type="button" class="skip" onclick={skip} disabled={done}>Skip</button>
	</div>
</div>

<style>
	.panel {
		padding: 26px;
		border-radius: var(--radius-lg);
		background: var(--color-neutral-900);
		color: var(--td-ink);
	}
	.head {
		display: flex;
		align-items: center;
		gap: 20px;
	}
	.platter {
		flex: none;
		display: grid;
		place-items: center;
		width: 104px;
		height: 104px;
		border-radius: 50%;
		background:
			conic-gradient(from 20deg, transparent 0 8%, rgba(255, 255, 255, 0.09) 12%, transparent 17% 58%, rgba(255, 255, 255, 0.07) 63%, transparent 68%),
			repeating-radial-gradient(circle, #171511 0 3px, #242019 3px 5px);
		animation: td-spin 1.8s linear infinite;
	}
	.platter span {
		width: 36px;
		height: 36px;
		border-radius: 50%;
		background: radial-gradient(circle, #171511 0 3px, var(--color-accent) 3.5px);
	}
	.eyebrow,
	.artist {
		color: var(--color-neutral-400);
	}
	.title {
		font-family: var(--font-heading);
		font-size: 21px;
		line-height: 1.15;
		margin: 4px 0;
	}
	ul {
		list-style: none;
		padding: 0;
		margin: 20px 0;
	}
	li {
		display: flex;
		gap: 14px;
		padding: 10px;
		border-top: 1px solid #423d33;
	}
	li.now {
		background: #3d372c;
	}
	li.off .t {
		text-decoration: line-through;
	}
	.no,
	.len {
		color: var(--color-neutral-400);
		font-variant-numeric: tabular-nums;
	}
	.s {
		margin-left: auto;
		font-size: 13px;
		color: var(--color-accent-2-400);
	}
	.btns {
		display: flex;
		gap: 10px;
	}
	button {
		cursor: pointer;
		padding: 11px 18px;
		border-radius: var(--radius-md);
	}
	.go {
		flex: 1;
		border: 0;
		font-family: var(--font-heading);
		font-size: 14px;
		background: var(--color-accent);
		color: #201e1d;
	}
	.skip {
		font: inherit;
		font-size: 13px;
		border: 1px solid #4a4438;
		background: transparent;
		color: var(--td-ink-2);
	}
	.skip:disabled {
		opacity: 0.45;
		cursor: default;
	}
</style>
