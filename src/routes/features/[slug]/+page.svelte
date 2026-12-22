<script>
	import Feature from '$lib/Feature.svelte';
	import Join from '$lib/Join.svelte';

	let { data } = $props();
	const f = $derived(data.feature);
</script>

<svelte:head>
	<title>{f.name} — Tapedeck</title>
	<meta name="description" content="{f.title} {f.blurb}" />
</svelte:head>

<header class="page-head">
	<div class="wrap">
		<a class="back" href="/features/">Features</a>
		<h1>{f.title}</h1>
	</div>
</header>

{#key f.slug}
	{#each f.sections as s, i (s.title)}
		<section class="band" class:surface={i % 2 === 0}>
			<div class="wrap"><Feature {...s} flip={i % 2 === 1} /></div>
		</section>
	{/each}
{/key}

<section class="also">
	<div class="wrap grid-240">
		{#each f.also as [lead, rest] (lead)}
			<p><strong>{lead}</strong> {rest}</p>
		{/each}
		<a href="/features/{data.next.slug}/">Next: {data.next.name} →</a>
	</div>
</section>

<Join />

<style>
	.back {
		font-size: 15px;
		text-decoration: none;
	}
	.also {
		padding: 40px 32px;
		background: var(--td-band-2);
		color: var(--td-band-2-ink);
	}
	.also p {
		margin: 0;
		font-size: 16px;
	}
	.also a {
		color: inherit;
		font-weight: 600;
	}
	@media (max-width: 640px) {
		.also {
			padding: 32px 20px;
		}
	}
</style>
