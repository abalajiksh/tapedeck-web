<script>
	import Shot from '$lib/Shot.svelte';
	import Join from '$lib/Join.svelte';
	import { FEATURES } from '$lib/features.js';

	const MORE = [
		['Share with your household', 'Follow each other’s decks, once you both agree.', '/patch/'],
		['Ask an assistant', 'Connect Claude or another AI, and choose what it can see.', 'https://docs.tapedeck.cc/developers/ai-connections/'],
		['Put it on your site', 'What’s playing now, and feeds of your notes and concerts.', 'https://docs.tapedeck.cc/guides/now-playing-on-your-site/'],
		['Keep it safe', 'Back up the whole deck to one file and restore it anywhere.', 'https://docs.tapedeck.cc/guides/move-or-archive/']
	];
</script>

<svelte:head>
	<title>Features — Tapedeck</title>
	<meta name="description" content="What Tapedeck does: collect every listen, know how you played it, keep your records and concerts, and look back." />
</svelte:head>

<header class="page-head">
	<div class="wrap"><h1>What it does</h1></div>
</header>

<section class="band top">
	<div class="wrap cards">
		{#each FEATURES as f (f.slug)}
			<a class="fcard" href="/features/{f.slug}/">
				<Shot name={f.shot} alt="" />
				<h2>{f.name}</h2>
				<p>{f.blurb}</p>
			</a>
		{/each}
	</div>
</section>

<section class="band surface">
	<div class="wrap grid-240">
		{#each MORE as [title, body, href] (title)}
			<a class="small" {href}>
				<h3>{title}</h3>
				<p>{body}</p>
			</a>
		{/each}
	</div>
</section>

<Join />

<style>
	.page-head {
		padding-bottom: 36px;
	}
	.page-head h1 {
		margin: 0;
	}
	.top {
		padding-top: 0;
	}
	.cards {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(min(420px, 100%), 1fr));
		gap: 44px 32px;
	}
	a {
		color: inherit;
		text-decoration: none;
	}
	a:hover h2,
	a:hover h3 {
		color: var(--color-accent-700);
	}
	h2 {
		font-size: 27px;
		margin: 20px 0 4px;
	}
	h3 {
		font-size: 19px;
		margin: 0 0 6px;
	}
	p {
		margin: 0;
		font-size: 16px;
		color: var(--color-neutral-700);
	}
</style>
