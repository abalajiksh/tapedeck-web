<script>
	import Shot from '$lib/Shot.svelte';
	import ChainMatch from '$lib/mock/ChainMatch.svelte';
	import Delivery from '$lib/mock/Delivery.svelte';
	import Side from '$lib/mock/Side.svelte';
	import Sources from '$lib/mock/Sources.svelte';

	/* One idea: a heading, a sentence, and a screenshot or a mock-up beside it. */
	let { title, body, shot, alt, mock, more, moreLabel = 'How it works', flip = false } = $props();

	const MOCKS = { chain: ChainMatch, delivery: Delivery, side: Side, sources: Sources };
	const Mock = $derived(MOCKS[mock]);
</script>

<div class="row" class:flip class:wide={!!shot}>
	<div class="words">
		<h2 class="h2">{title}</h2>
		<p class="para">{body}</p>
		{#if more}<a class="more" href={more}>{moreLabel} →</a>{/if}
	</div>
	<div class="visual">
		{#if Mock}<Mock />{:else}<Shot name={shot} {alt} />{/if}
	</div>
</div>

<style>
	.row {
		display: grid;
		grid-template-columns: minmax(0, 1fr) minmax(0, 1.25fr);
		gap: 56px;
		align-items: center;
	}
	.row.wide {
		grid-template-columns: minmax(0, 1fr) minmax(0, 1.7fr);
	}
	.row.flip {
		grid-template-columns: minmax(0, 1.25fr) minmax(0, 1fr);
	}
	.row.wide.flip {
		grid-template-columns: minmax(0, 1.7fr) minmax(0, 1fr);
	}
	.flip .words {
		order: 2;
	}
	.h2 {
		line-height: 1.08;
		text-wrap: balance;
	}
	.para {
		margin: 14px 0 16px;
	}
	.more {
		font-size: 15px;
		font-weight: 600;
		text-decoration: none;
	}
	.more:hover {
		text-decoration: underline;
	}
	@media (max-width: 860px) {
		.row,
		.row.wide,
		.row.flip,
		.row.wide.flip {
			grid-template-columns: minmax(0, 1fr);
			gap: 26px;
		}
		.flip .words {
			order: 0;
		}
	}
</style>
