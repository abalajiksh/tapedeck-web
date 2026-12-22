<script>
	const GROUPS = [
		['Media servers', ['Plex', 'Jellyfin', 'Navidrome', 'Emby', 'Roon']],
		['Network players', ['UPnP / DLNA', 'MPD', 'Lyrion', 'Music Assistant']],
		['Scrobblers', ['Pano Scrobbler', 'fooyin', 'Web Scrobbler', 'multi-scrobbler']],
		['Radio', ['Radio Browser', 'ARD', 'DAB+', 'FM']],
		['Your old history', ['Spotify', 'Apple Music', 'YouTube Music', 'Last.fm', 'ListenBrainz', 'Rockbox']]
	];
</script>

<div class="groups">
	{#each GROUPS as [name, items] (name)}
		<div class="g">
			<div class="eyebrow">{name}</div>
			<div class="chips">{#each items as x (x)}<span>{x}</span>{/each}</div>
		</div>
	{/each}
</div>

<style>
	.groups {
		border-top: 1px solid var(--color-divider);
	}
	.g {
		display: grid;
		grid-template-columns: 150px 1fr;
		gap: 16px;
		align-items: center;
		padding: 16px 0;
		border-bottom: 1px solid var(--color-divider);
	}
	.eyebrow {
		color: var(--color-neutral-700);
	}
	.chips {
		display: flex;
		flex-wrap: wrap;
		gap: 8px;
	}
	.chips span {
		padding: 6px 12px;
		font-size: 14px;
		border-radius: var(--radius-sm);
		background: var(--color-neutral-100);
		border: 1px solid var(--color-divider);
	}
	@media (max-width: 560px) {
		.g {
			grid-template-columns: 1fr;
			gap: 10px;
		}
	}
</style>
