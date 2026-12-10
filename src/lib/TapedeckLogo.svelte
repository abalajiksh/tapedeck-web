<!--
  Tapedeck cassette, copied from the app (abksh/tapedeck,
  web/src/lib/components/TapedeckLogo.svelte) — the paths are the app's, not
  redrawn, so tapedeck.cc and a running deck show the same mark. If the app's
  logo changes, copy it again rather than editing it here.

  The shell is currentColor and every hole is a real cutout, so it follows the
  text colour of its parent in either theme.

  <TapedeckLogo />                               48 px wide, decorative
  <TapedeckLogo width={96} title="Tapedeck" />   standalone, announced
-->
<script>
	// width: rendered width in px; height follows the 64:40 cassette.
	// title: accessible name. Leave empty when a visible "Tapedeck" sits beside it.
	let { width = 48, title = '' } = $props();
</script>

<svg
	class="td-logo"
	viewBox="0 0 64 40"
	{width}
	height={width * 0.625}
	role={title ? 'img' : undefined}
	aria-label={title || undefined}
	aria-hidden={title ? undefined : 'true'}
	focusable="false"
>
	<path class="shell" fill-rule="evenodd" d="M5 0H59A5 5 0 0 1 64 5V35A5 5 0 0 1 59 40H5A5 5 0 0 1 0 35V5A5 5 0 0 1 5 0ZM21 12H43A7 7 0 0 1 50 19V19A7 7 0 0 1 43 26H21A7 7 0 0 1 14 19V19A7 7 0 0 1 21 12ZM17 40L20.5 32H43.5L47 40Z" />
	<path class="label" d="M8.5 4.5H55.5A1.5 1.5 0 0 1 57 6V6A1.5 1.5 0 0 1 55.5 7.5H8.5A1.5 1.5 0 0 1 7 6V6A1.5 1.5 0 0 1 8.5 4.5Z" />
	<path class="tape" fill-rule="evenodd" d="M16 19A6 6 0 1 0 28 19A6 6 0 1 0 16 19ZM19.7 19A2.3 2.3 0 1 0 24.3 19A2.3 2.3 0 1 0 19.7 19ZM38 19A4 4 0 1 0 46 19A4 4 0 1 0 38 19ZM40.2 19A1.8 1.8 0 1 0 43.8 19A1.8 1.8 0 1 0 40.2 19Z" />
	<path class="tape" d="M23.5 35H40.5A1 1 0 0 1 41.5 36V36A1 1 0 0 1 40.5 37H23.5A1 1 0 0 1 22.5 36V36A1 1 0 0 1 23.5 35Z" />
</svg>

<style>
	.td-logo {
		display: block;
		flex-shrink: 0;
	}
	.shell {
		fill: currentColor;
	}
	.label {
		fill: var(--td-logo-label, #c8553d);
	}
	.tape {
		fill: var(--td-logo-tape, #e9a23b);
	}
</style>
