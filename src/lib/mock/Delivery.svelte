<script>
	/* The standard delivery score: the weakest link wins. Values from the docs'
	   concepts/audio-quality; change them there first. */
	const FILES = [['FLAC 24/192', 100], ['CD rip', 100], ['MP3 320', 90], ['MP3 192', 75]];
	const LINKS = [['Wired', 100], ['LDAC', 90], ['aptX', 75], ['SBC', 50]];
	let f = $state(0);
	let l = $state(3);
	const score = $derived(Math.min(FILES[f][1], LINKS[l][1]));
</script>

<div class="panel">
	<div class="eyebrow">The file</div>
	<div class="pillrow">
		{#each FILES as [name], i (name)}
			<button type="button" class="pill" class:on={i === f} aria-pressed={i === f} onclick={() => (f = i)}>{name}</button>
		{/each}
	</div>
	<div class="eyebrow gap">How it reached you</div>
	<div class="pillrow">
		{#each LINKS as [name], i (name)}
			<button type="button" class="pill" class:on={i === l} aria-pressed={i === l} onclick={() => (l = i)}>{name}</button>
		{/each}
	</div>
	<div class="read" aria-live="polite">
		<span class="num">{score}</span>
		<div class="bar"><div style:width={score + '%'}></div></div>
	</div>
	<p>The weakest link sets the score.</p>
</div>

<style>
	.panel {
		padding: 26px;
		border-radius: var(--radius-lg);
		background: var(--color-neutral-900);
		color: var(--td-ink);
	}
	.pillrow {
		margin-top: 10px;
	}
	.gap {
		margin-top: 22px;
	}
	.eyebrow {
		color: var(--color-neutral-400);
	}
	.pill {
		color: var(--td-ink-2);
		border-color: #4a4438;
	}
	.pill.on {
		background: var(--color-accent);
		border-color: var(--color-accent);
		color: #201e1d;
	}
	.read {
		display: flex;
		align-items: center;
		gap: 20px;
		margin-top: 24px;
	}
	.num {
		font-family: var(--font-heading);
		font-size: 60px;
		line-height: 1;
		min-width: 112px;
	}
	.bar {
		flex: 1;
		height: 8px;
		border-radius: 999px;
		background: #4a4438;
		overflow: hidden;
	}
	.bar div {
		height: 100%;
		background: var(--color-accent);
		transition: width 0.3s ease;
	}
	p {
		margin: 14px 0 0;
		font-size: 14px;
		color: var(--color-neutral-400);
	}
</style>
