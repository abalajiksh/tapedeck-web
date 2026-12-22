<script>
	import DiscordIcon from '$lib/DiscordIcon.svelte';
	import { DISCORD_INVITE, SOURCE_URL } from '$lib/community.js';
</script>

<!-- The closing band on most pages: install it, or come and say hi. -->
<section class="band dark">
	<div class="wrap" class:two={!!DISCORD_INVITE}>
		<div>
			<h2 class="h2 on-dark">Run your own.</h2>
			<p>One binary or one container. A Raspberry Pi is enough.</p>
			<div class="btn-row">
				<a class="btn accent-btn" href="https://docs.tapedeck.cc/install/">Install Tapedeck</a>
				<a class="btn outline-btn" href={SOURCE_URL}>Source code</a>
			</div>
		</div>
		{#if DISCORD_INVITE}
			<div>
				<h2 class="h2 on-dark">Come say hi.</h2>
				<p>Questions, ideas, or just what you’re listening to.</p>
				<div class="btn-row">
					<a class="btn outline-btn" href={DISCORD_INVITE} target="_blank" rel="noopener"><DiscordIcon /> Join the Discord</a>
				</div>
			</div>
		{/if}
	</div>
</section>

<style>
	.two {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(min(320px, 100%), 1fr));
		gap: 48px;
	}
	p {
		font-size: 17px;
		color: var(--td-ink-2);
		margin: 0 0 24px;
	}
</style>
