<script>
	/* A screenshot of the app, in the reader's theme. The files come from the docs
	   site's set (td-docs/src/assets/shots), cropped and re-encoded: see README.
	   The hidden one of the pair is display:none and lazy, so it never downloads. */
	let { name, alt } = $props();
</script>

<figure class="shot">
	<img class="shot-light" src="/shots/{name}.light.webp" {alt} width="1400" height="896" loading="lazy" decoding="async" />
	<img class="shot-dark" src="/shots/{name}.dark.webp" {alt} width="1400" height="896" loading="lazy" decoding="async" />
</figure>

<style>
	.shot {
		border-radius: var(--radius-lg);
		overflow: hidden;
		border: 1px solid var(--color-divider);
		box-shadow: var(--shadow-lg);
	}
	img {
		width: 100%;
		height: auto;
		aspect-ratio: 1400 / 896;
		object-fit: cover;
		object-position: top;
	}
</style>
