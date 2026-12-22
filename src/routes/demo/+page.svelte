<script>
	import Join from '$lib/Join.svelte';
	import { DEMO_URL, ACCOUNT, RESET_AT, RULES } from '$lib/demoData.js';

	// Same pattern as the install page: a copy button that falls back to the
	// text simply being there to select when the clipboard is refused.
	let copied = $state(null);

	async function copy(what, text) {
		try {
			await navigator.clipboard.writeText(text);
			copied = what;
			setTimeout(() => copied === what && (copied = null), 1600);
		} catch {
			// No clipboard permission. The field is selectable either way.
		}
	}
</script>

<svelte:head>
	<title>The live demo — Tapedeck</title>
	<meta
		name="description"
		content="Sign in to the public Tapedeck demo with the shared admin account. It runs the real binary on a Raspberry Pi, and the whole database is rebuilt every night."
	/>
</svelte:head>

<header class="page-head">
	<div class="wrap">
		<h1>Try it with years of listening already in it.</h1>
		<p class="lede">The real thing, running on a Raspberry Pi Zero 2 W. Wiped at {RESET_AT} every night.</p>
	</div>
</header>

<section class="band surface">
	<div class="wrap">
		<div class="signin">
			<div class="creds">
				<h2 class="h2 flush">The shared account</h2>
				<div class="field">
					<span class="field-l">Username</span>
					<code class="field-v">{ACCOUNT.username}</code>
					<button
						type="button"
						class="copy"
						onclick={() => copy('user', ACCOUNT.username)}
						aria-label="Copy the username">{copied === 'user' ? 'Copied' : 'Copy'}</button
					>
				</div>

				<div class="field">
					<span class="field-l">Password</span>
					<code class="field-v">{ACCOUNT.password}</code>
					<button
						type="button"
						class="copy"
						onclick={() => copy('pass', ACCOUNT.password)}
						aria-label="Copy the password">{copied === 'pass' ? 'Copied' : 'Copy'}</button
					>
				</div>

				<div class="cta-row">
					<a
						class="btn btn-primary big"
						href={DEMO_URL}
						target="_blank"
						rel="noopener">Open the demo in a new tab ↗</a
					>
				</div>
			</div>

			<aside class="warn-card">
				<span class="tag warn-tag">Read this first</span>
				<p class="warn-lede">
					This login is <strong>admin, and public</strong>. Anything you connect to it, anyone can read.
				</p>
			</aside>
		</div>
	</div>
</section>

<section class="band">
	<div class="wrap">
		<h2 class="h2">Three house rules</h2>
		<div class="rules mt">
			{#each RULES as r (r.n)}
				<article class="rule" class:warn={r.tone === 'warn'}>
					<div class="rule-n">{r.n}</div>
					<div>
						<h3 class="rule-t">{r.title}</h3>
						<p class="rule-b">{r.body}</p>
					</div>
				</article>
			{/each}
		</div>
	</div>
</section>

<Join />

<style>
	.flush {
		margin-bottom: 10px;
	}
	.mt {
		margin-top: 26px;
	}
	.cta-row {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 12px;
		margin-top: 32px;
	}
	.cta-row .btn {
		font-size: 15px;
		padding: 12px 22px;
		text-decoration: none;
	}
	.btn.big {
		font-size: 16px;
		padding: 14px 26px;
	}

	/* ── the sign-in panel ────────────────────────────── */
	.signin {
		display: grid;
		grid-template-columns: 1.25fr 1fr;
		gap: 30px;
		align-items: start;
	}
	.creds {
		padding: 34px;
		border-radius: var(--radius-lg);
		border: 1px solid var(--color-divider);
		background: var(--color-bg);
		box-shadow: var(--shadow-sm);
	}
	.field {
		display: flex;
		align-items: center;
		gap: 14px;
		margin-top: 14px;
		padding: 14px 18px;
		border-radius: var(--radius-md);
		border: 1px solid var(--color-divider);
		background: var(--color-neutral-100);
	}
	.field-l {
		flex: 0 0 86px;
		font-size: 12px;
		letter-spacing: 0.04em;
		text-transform: uppercase;
		color: var(--color-neutral-500);
	}
	.field-v {
		flex: 1 1 auto;
		min-width: 0;
		overflow-x: auto;
		font-family: ui-monospace, SFMono-Regular, Menlo, monospace;
		font-size: 17px;
		font-weight: 600;
		letter-spacing: 0.01em;
		color: var(--color-text);
		user-select: all;
	}
	.copy {
		flex: 0 0 auto;
		cursor: pointer;
		font: inherit;
		font-size: 12px;
		line-height: 1;
		padding: 8px 14px;
		border-radius: var(--radius-md);
		border: 1px solid var(--color-divider);
		background: var(--color-bg);
		color: var(--color-text);
	}
	.copy:hover {
		border-color: var(--color-accent);
		color: var(--color-accent-700);
	}
	.creds .cta-row {
		margin-top: 24px;
	}

	/* ── the warning beside it ────────────────────────── */
	.warn-card {
		padding: 30px;
		border-radius: var(--radius-lg);
		border: 1px solid var(--color-accent-400);
		background: var(--color-accent-100);
	}
	.warn-tag {
		background: var(--color-accent-700);
		color: var(--color-bg);
	}
	.warn-lede {
		margin: 16px 0 0;
		font-size: 17px;
		line-height: 1.5;
		color: var(--color-accent-900);
	}

	/* ── the rules ────────────────────────────────────── */
	.rules {
		display: grid;
		gap: 16px;
	}
	.rule {
		display: grid;
		grid-template-columns: 54px 1fr;
		gap: 20px;
		padding: 26px 28px;
		border-radius: var(--radius-lg);
		border: 1px solid var(--color-divider);
		background: var(--color-bg);
	}
	.rule.warn {
		border-color: var(--color-accent-400);
		background: var(--color-accent-100);
	}
	.rule-n {
		display: grid;
		place-items: center;
		width: 44px;
		height: 44px;
		border-radius: 50%;
		font-size: 18px;
		font-weight: 700;
		background: var(--color-neutral-200);
		color: var(--color-text);
	}
	.rule.warn .rule-n {
		background: var(--color-accent-700);
		color: var(--color-bg);
	}
	.rule-t {
		margin: 4px 0 0;
		font-size: 19px;
		line-height: 1.3;
	}
	.rule-b {
		margin: 10px 0 0;
		font-size: 15px;
		line-height: 1.65;
		color: var(--color-text);
	}
	/* The warn card is light in both themes, so its text cannot inherit the
	   theme's ink — in dark mode that is cream on cream. */
	.rule.warn .rule-t,
	.rule.warn .rule-b {
		color: var(--color-accent-900);
	}

	@media (max-width: 900px) {
		.signin {
			grid-template-columns: 1fr;
		}
	}
	@media (max-width: 560px) {
		.creds {
			padding: 24px;
		}
		.field {
			flex-wrap: wrap;
			gap: 10px;
		}
		.field-l {
			flex-basis: 100%;
		}
		.rule {
			grid-template-columns: 1fr;
			gap: 14px;
		}
	}
</style>
