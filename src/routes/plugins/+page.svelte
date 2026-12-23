<script>
	let { data } = $props();

	let cat = $state('All');
	const shown = $derived(
		cat === 'All' ? data.plugins : data.plugins.filter((p) => p.category === cat)
	);

	const stat = (key) => data.status[key];
	const cardBg = (p) => (p.status === 'shipped' ? 'var(--color-surface)' : 'var(--color-neutral-100)');
	const cardBorder = (p) => (p.status === 'dev' ? 'var(--color-accent-300)' : 'var(--color-divider)');
</script>

<svelte:head>
	<title>Plugins & clients — Tapedeck</title>
	<meta
		name="description"
		content="Every plugin and client that talks to a Tapedeck deck, with an honest status on each."
	/>
</svelte:head>

<header class="hd">
	<div class="wrap">
		<h1>Plugins &amp; clients</h1>
		<p class="lede">
			Anything that speaks ListenBrainz already works. These add more, and each one says how finished it is.
		</p>
	</div>
</header>

<section class="listing">
	<div class="wrap">
		<div class="filters" role="group" aria-label="Filter plugins by category">
			{#each data.categories as c (c)}
				<button
					type="button"
					aria-pressed={cat === c}
					onclick={() => (cat = c)}
					style:border-color={cat === c ? 'var(--color-accent)' : 'var(--color-divider)'}
					style:background={cat === c ? 'var(--color-accent)' : 'transparent'}
					style:color={cat === c ? 'var(--color-bg)' : 'var(--color-text)'}>{c}</button
				>
			{/each}
		</div>

		<div class="grid">
			{#each shown as p (p.slug)}
				<article class="pcard" style:background={cardBg(p)} style:border-color={cardBorder(p)}>
					<div class="top">
						<span class="tag" style:background={stat(p.status).bg} style:color={stat(p.status).fg}
							>{stat(p.status).label}</span
						>
						<span class="kind">{p.kind}</span>
					</div>
					<h2 class="pname">
						{#if p.hasPage}
							<a href="/plugins/{p.slug}/">{p.name}</a>
						{:else}
							{p.name}
						{/if}
					</h2>
					{#if p.by}<div class="by">{p.by}</div>{/if}
					<p class="body">{p.summary}</p>
					{#if p.adds}
						<div class="adds"><strong>What it adds:</strong> {p.adds}</div>
					{/if}
					{#if p.upstream.length}
						<div class="upstream">
							<span class="ueyebrow">Waiting on upstream</span>
							<ul>
								{#each p.upstream as u (u.url)}
									<li>
										<a href={u.url} rel="noopener">{u.label}</a>
										{#if u.note}<span class="unote">{u.note}</span>{/if}
									</li>
								{/each}
							</ul>
						</div>
					{/if}
					<div class="actions">
						{#if p.hasPage}
							<a class="btn btn-secondary" href="/plugins/{p.slug}/">Read more</a>
						{/if}
						{#if p.docs}
							<a class="btn btn-ghost" href={p.docs}>Docs</a>
						{/if}
						{#if p.link}
							<a class="btn btn-ghost" href={p.link} rel="noopener">{p.linkLabel}</a>
						{/if}
					</div>
				</article>
			{/each}
		</div>

		{#if shown.length === 0}
			<p class="empty">Nothing in {cat} yet.</p>
		{/if}

	</div>
</section>

<section class="road">
	<div class="wrap">
		<h2 class="h2">On the roadmap</h2>
		<div class="roadlist">
			{#each data.roadmap as r (r.title)}
				<div class="ritem">
					<span class="tag" style:background={stat(r.status).bg} style:color={stat(r.status).fg}
						>{stat(r.status).label}</span
					>
					<span class="rtext">
						<span class="rtitle">{r.title}</span>
						<span class="rbody">{r.body}</span>
					</span>
				</div>
			{/each}
		</div>
	</div>
</section>

<section class="cta">
	<div class="wrap">
		<h2 class="ch">Made something for Tapedeck?</h2>
		<div class="cbtns">
			<a class="btn primary" href="https://github.com/abalajiksh/tapedeck-web#adding-your-plugin-to-the-site">List your plugin</a>
			<a class="btn outline" href="https://docs.tapedeck.cc/developers/build-a-client/">Build a client</a>
		</div>
	</div>
</section>

<style>
	.wrap {
		max-width: 1180px;
		margin: 0 auto;
	}
	.hd {
		padding: 80px 32px 48px;
	}
	h1 {
		font-size: clamp(40px, 4.8vw, 66px);
		letter-spacing: -0.03em;
		line-height: 1.03;
		margin: 18px 0 0;
		max-width: 17ch;
	}
	.lede {
		font-size: 19px;
		max-width: 60ch;
		margin-top: 20px;
		color: var(--color-neutral-700);
		text-wrap: pretty;
	}

	.listing {
		padding: 0 32px 80px;
	}
	.filters {
		display: flex;
		flex-wrap: wrap;
		gap: 8px;
		margin-bottom: 22px;
	}
	.filters button {
		cursor: pointer;
		font: inherit;
		font-size: 13.5px;
		padding: 8px 16px;
		border-radius: var(--radius-md);
		border: 1px solid var(--color-divider);
	}
	.grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(330px, 1fr));
		gap: 16px;
	}
	.pcard {
		display: flex;
		flex-direction: column;
		padding: 26px 28px;
		border-radius: var(--radius-lg);
		border: 1px solid var(--color-divider);
	}
	.top {
		display: flex;
		align-items: center;
		gap: 10px;
	}
	.kind {
		margin-left: auto;
		font-size: 11px;
		letter-spacing: 0.1em;
		text-transform: uppercase;
		color: var(--color-neutral-600);
	}
	.pname {
		font-family: var(--font-heading);
		font-size: 22px;
		font-weight: var(--font-heading-weight);
		line-height: 1.15;
		margin: 14px 0 0;
	}
	.pname a {
		color: inherit;
		text-decoration: none;
	}
	.pname a:hover {
		color: var(--color-accent-700);
	}
	.by {
		font-size: 12.5px;
		color: var(--color-neutral-600);
		margin-top: 2px;
	}
	.body {
		margin: 12px 0 0;
		font-size: 14.5px;
		color: var(--color-neutral-700);
		flex: 1;
		text-wrap: pretty;
	}
	.adds {
		font-size: 13px;
		color: var(--color-neutral-700);
		margin-top: 12px;
		padding-top: 12px;
		border-top: 1px solid var(--color-divider);
	}
	.upstream {
		margin-top: 12px;
		padding-top: 12px;
		border-top: 1px solid var(--color-divider);
	}
	.ueyebrow {
		display: block;
		font-size: 11px;
		letter-spacing: 0.1em;
		text-transform: uppercase;
		color: var(--color-neutral-600);
	}
	.upstream ul {
		list-style: none;
		margin: 6px 0 0;
		padding: 0;
		display: flex;
		flex-direction: column;
		gap: 8px;
	}
	.upstream li {
		font-size: 13px;
		color: var(--color-neutral-700);
	}
	.upstream a {
		font-family: ui-monospace, SFMono-Regular, Menlo, monospace;
		font-size: 12.5px;
	}
	.unote {
		display: block;
		margin-top: 2px;
		text-wrap: pretty;
	}

	.actions {
		display: flex;
		flex-wrap: wrap;
		gap: 8px;
		margin-top: 14px;
	}
	.actions .btn {
		text-decoration: none;
	}
	.empty {
		color: var(--color-neutral-600);
		font-size: 15px;
	}

	.h2 {
		font-size: 38px;
		letter-spacing: -0.02em;
		max-width: 22ch;
	}

	.road {
		padding: 80px 32px;
		background: var(--color-surface);
	}
	.roadlist {
		display: flex;
		flex-direction: column;
		gap: 10px;
		margin-top: 30px;
	}
	.ritem {
		display: flex;
		gap: 20px;
		align-items: flex-start;
		padding: 20px 24px;
		border-radius: var(--radius-lg);
		background: var(--color-neutral-100);
		border: 1px solid var(--color-divider);
	}
	.ritem .tag {
		flex: none;
		margin-top: 2px;
	}
	.rtext {
		min-width: 0;
	}
	.rtitle {
		display: block;
		font-family: var(--font-heading);
		font-size: 18px;
	}
	.rbody {
		display: block;
		font-size: 14.5px;
		color: var(--color-neutral-700);
		margin-top: 4px;
	}

	.cta {
		padding: 84px 32px;
		background: var(--color-neutral-900);
		color: var(--td-ink);
	}
	.ch {
		font-size: clamp(30px, 3.6vw, 44px);
		letter-spacing: -0.02em;
		color: var(--td-ink);
		margin: 0;
	}
	.cbtns {
		display: flex;
		flex-wrap: wrap;
		gap: 12px;
		margin-top: 22px;
	}
	.cbtns .btn {
		text-decoration: none;
		padding: 13px 24px;
		font-size: 15px;
	}
	.primary {
		background: var(--color-accent);
		color: var(--color-neutral-900);
	}
	.outline {
		border: 1px solid #4a4438;
		color: var(--td-ink-2);
	}

	@media (max-width: 640px) {
		.hd {
			padding: 52px 20px 36px;
		}
		.listing {
			padding: 0 20px 56px;
		}
		.road,
		.cta {
			padding: 56px 20px;
		}
		.grid {
			grid-template-columns: 1fr;
		}
		.ritem {
			flex-direction: column;
			gap: 10px;
		}
	}
</style>
