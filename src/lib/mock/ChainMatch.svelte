<script>
	/* How a listen finds its chain, first match wins. Order as in the docs'
	   concepts/signal-chains. */
	const RULES = [
		['The player names it', 'chain: "desk"', 'Desk'],
		['The output it came from', 'output: "Schiit Mimir"', 'Desk'],
		['A rule for the app', 'service: "Tidal"', 'Kitchen'],
		['The app’s token', 'token: "Pano on my phone"', 'Walk home'],
		['The machine', 'device: "living-room-pi"', 'Living room']
	];
	let on = $state(1);
</script>

<div class="panel">
	<div class="eyebrow">What the player sent</div>
	<div class="out">
		<code>{RULES[on][1]}</code>
		<span aria-hidden="true">→</span>
		<strong>{RULES[on][2]}</strong>
	</div>
	<div class="rules">
		{#each RULES as [title], i (title)}
			<button type="button" class:on={i === on} aria-pressed={i === on} onclick={() => (on = i)}>
				<span class="n">{i + 1}</span>{title}
			</button>
		{/each}
	</div>
	<p>First match wins. No match? It asks you once.</p>
</div>

<style>
	.panel {
		padding: 26px;
		border-radius: var(--radius-lg);
		border: 1px solid var(--color-divider);
		background: var(--color-neutral-100);
	}
	.out {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 10px;
		min-height: 54px;
		margin: 10px 0 16px;
	}
	.out strong {
		font-family: var(--font-heading);
		font-weight: 400;
		font-size: 21px;
	}
	code {
		font-size: 13.5px;
		padding: 7px 11px;
		border-radius: var(--radius-sm);
		background: var(--color-neutral-200);
	}
	.rules {
		display: grid;
		gap: 8px;
	}
	button {
		display: flex;
		align-items: center;
		gap: 12px;
		padding: 11px 14px;
		text-align: left;
		cursor: pointer;
		font: inherit;
		color: inherit;
		border-radius: var(--radius-md);
		border: 1px solid var(--color-divider);
		background: transparent;
	}
	button.on {
		background: var(--td-tint);
		border-color: var(--td-tint-edge);
	}
	.n {
		font-family: var(--font-heading);
		color: var(--color-accent-700);
	}
	p {
		margin: 16px 0 0;
		font-size: 14px;
		color: var(--color-neutral-700);
	}
</style>
