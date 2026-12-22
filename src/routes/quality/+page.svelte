<script>
	import Join from '$lib/Join.svelte';
	import { TESTED, GAPS } from '$lib/qualityData.js';
	import { SOURCE_URL } from '$lib/community.js';
</script>

<svelte:head>
	<title>Tested, and known gaps — Tapedeck</title>
	<meta name="description" content="How Tapedeck is tested, and what isn't proven yet." />
</svelte:head>

<header class="page-head">
	<div class="wrap">
		<h1>What’s tested, and what isn’t yet.</h1>
	</div>
</header>

{#each [['Tested', TESTED], ['Known gaps', GAPS]] as [title, items], i (title)}
	<section class="band" class:surface={i === 0}>
		<div class="wrap split">
			<h2 class="h2">{title}</h2>
			<dl>
				{#each items as [k, v] (k)}
					<div><dt>{k}</dt><dd>{v}</dd></div>
				{/each}
			</dl>
		</div>
	</section>
{/each}

<section class="ask">
	<div class="wrap">Found something wrong? <a href="{SOURCE_URL}/issues">Open an issue on Codeberg</a>.</div>
</section>

<Join />

<style>
	h1 {
		margin: 0;
	}
	.split {
		display: grid;
		grid-template-columns: 260px minmax(0, 1fr);
		gap: 40px;
	}
	dl {
		margin: 0;
	}
	dl div {
		display: grid;
		grid-template-columns: 180px minmax(0, 1fr);
		gap: 20px;
		padding: 14px 0;
		border-top: 1px solid var(--color-divider);
		font-size: 16px;
	}
	dt {
		font-weight: 600;
	}
	dd {
		margin: 0;
		color: var(--color-neutral-700);
	}
	.ask {
		padding: 26px 32px;
		background: var(--td-band-2);
		color: var(--td-band-2-ink);
	}
	.ask a {
		color: inherit;
	}
	@media (max-width: 760px) {
		.split,
		dl div {
			grid-template-columns: minmax(0, 1fr);
			gap: 4px;
		}
		.split {
			gap: 20px;
		}
		.ask {
			padding: 22px 20px;
		}
	}
</style>
