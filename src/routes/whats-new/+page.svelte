<script>
	import Shot from '$lib/Shot.svelte';
	import Join from '$lib/Join.svelte';
	import { RELEASES } from '$lib/releases.js';
	import { SOURCE_URL } from '$lib/community.js';
</script>

<svelte:head>
	<title>What’s new — Tapedeck</title>
	<meta name="description" content="What changed in each Tapedeck release, in a few lines." />
</svelte:head>

<header class="page-head">
	<div class="wrap"><h1>What’s new</h1></div>
</header>

<section class="list">
	<div class="wrap">
		{#each RELEASES as r (r.version)}
			<article>
				<div class="when">
					<span class="v">{r.version}</span>
					<span class="d">{r.date}</span>
				</div>
				<div>
					<h2>{r.title}</h2>
					{#if r.shot}<div class="pic"><Shot name={r.shot} alt={r.alt} /></div>{/if}
					<ul>{#each r.items as i (i)}<li>{i}</li>{/each}</ul>
					{#if r.fixes}<p><strong>Fixed:</strong> {r.fixes}</p>{/if}
				</div>
			</article>
		{/each}
		<p class="all"><a href="{SOURCE_URL}/tags">Every release on Codeberg →</a></p>
	</div>
</section>

<Join />

<style>
	.page-head {
		padding-bottom: 20px;
	}
	.page-head h1 {
		margin: 0;
	}
	.list {
		padding: 0 32px 72px;
	}
	article {
		display: grid;
		grid-template-columns: 170px minmax(0, 680px);
		gap: 32px;
		padding: 40px 0;
		border-bottom: 1px solid var(--color-divider);
	}
	.v {
		display: block;
		font-family: var(--font-heading);
		font-size: 25px;
		line-height: 1.12;
		color: var(--color-accent-700);
	}
	.d {
		font-size: 14px;
		color: var(--color-neutral-700);
	}
	h2 {
		font-size: 25px;
	}
	.pic {
		margin: 18px 0;
	}
	ul {
		margin: 10px 0;
		padding-left: 20px;
		font-size: 16px;
	}
	li {
		margin: 4px 0;
	}
	article p {
		margin: 0;
		color: var(--color-neutral-700);
	}
	.all {
		margin: 28px 0 0;
	}
	@media (max-width: 640px) {
		.list {
			padding: 0 20px 48px;
		}
		article {
			grid-template-columns: minmax(0, 1fr);
			gap: 14px;
			padding: 30px 0;
		}
	}
</style>
