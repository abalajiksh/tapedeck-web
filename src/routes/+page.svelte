<script>
	import Deck from '$lib/mock/Deck.svelte';
	import Feature from '$lib/Feature.svelte';
	import Join from '$lib/Join.svelte';
	import { RELEASES } from '$lib/releases.js';

	// `version` is the latest Codeberg tag, read at build time; null if that
	// lookup failed, in which case it is simply left out.
	let { data } = $props();
	const latest = RELEASES[0];
</script>

<svelte:head>
	<title>Tapedeck — not just what you played, how you played it</title>
	<meta
		name="description"
		content="A self-hosted music journal. Tapedeck keeps every listen and the gear you heard it on, from streaming to vinyl to concerts."
	/>
</svelte:head>

<header class="hero">
	<div class="blob blob-a"></div>
	<div class="blob blob-b"></div>
	<div class="hero-grid">
		<div>
			<h1>Not just what you played.<br /><span class="accent">How you played it.</span></h1>
			<p class="lede">
				A music journal on your own server. It keeps every listen, and the gear you heard it on.
			</p>
			<div class="btn-row">
				<a class="btn btn-primary" href="/demo/">Try the live demo</a>
				<a class="btn btn-secondary" href="https://docs.tapedeck.cc/install/">Install it</a>
			</div>
			<p class="facts">Free and open source{data.version ? ` · v${data.version}` : ''}</p>
		</div>
		<div><Deck /></div>
	</div>
</header>

<section class="band surface">
	<div class="wrap">
		<Feature
			title="It hears everything you play"
			body="Your server, your streamer, your phone, the radio. Listens still go on to Last.fm and ListenBrainz."
			mock="sources"
			more="/features/collect/"
			moreLabel="Collect"
		/>
	</div>
</section>

<section class="band">
	<div class="wrap">
		<Feature
			title="It knows your gear"
			body="Which headphones, for how many hours, and whether that FLAC arrived as SBC."
			shot="chains-overview"
			alt="Signal Chains: hours logged, rooms, and a wiring diagram with one route lit."
			more="/features/how-you-played-it/"
			moreLabel="How you played it"
			flip
		/>
	</div>
</section>

<section class="band surface">
	<div class="wrap">
		<Feature
			title="It counts records too"
			body="Drop the needle and each track is logged. Concerts have a place here as well."
			mock="side"
			more="/features/shelf-and-concerts/"
			moreLabel="Shelf & concerts"
		/>
	</div>
</section>

<section class="band">
	<div class="wrap">
		<Feature
			title="And it’s a joy to look back"
			body="Pull an artist off the rack, replay a month, or see how your taste has moved."
			shot="rack"
			alt="The rack: shelves of cassettes, one pulled out to show its J-card."
			more="/features/look-back/"
			moreLabel="Look back"
			flip
		/>
	</div>
</section>

<section class="news">
	<div class="wrap">
		<span class="tag tag-accent-2">New in {latest.version}</span>
		<strong>{latest.title}</strong>
		<a href="/whats-new/">What’s new →</a>
	</div>
</section>

<Join />

<style>
	.hero {
		position: relative;
		padding: 88px 32px 96px;
		overflow: hidden;
	}
	.blob {
		position: absolute;
		border-radius: 50%;
		opacity: var(--td-blob-o);
	}
	.blob-a {
		top: -180px;
		right: -140px;
		width: 520px;
		height: 520px;
		background: var(--td-blob-1);
		filter: blur(8px);
	}
	.blob-b {
		bottom: -220px;
		left: -160px;
		width: 440px;
		height: 440px;
		background: var(--td-blob-2);
		filter: blur(10px);
	}
	.hero-grid {
		position: relative;
		max-width: 1180px;
		margin: 0 auto;
		display: grid;
		grid-template-columns: minmax(0, 1fr) minmax(0, 1fr);
		gap: 64px;
		align-items: center;
	}
	h1 {
		font-size: clamp(35px, 4.7vw, 64px);
		line-height: 1.02;
		margin: 0;
		letter-spacing: -0.03em;
		text-wrap: balance;
	}
	.accent {
		color: var(--color-accent-700);
	}
	.lede {
		max-width: 38ch;
		margin: 24px 0 30px;
	}
	.btn-row .btn {
		font-size: 15px;
		padding: 13px 24px;
	}
	.facts {
		margin: 22px 0 0;
		font-size: 14px;
		color: var(--color-neutral-700);
	}
	.news {
		padding: 26px 32px;
		background: var(--td-band-2);
		color: var(--td-band-2-ink);
	}
	.news .wrap {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 10px 16px;
	}
	.news a {
		margin-left: auto;
		color: inherit;
		font-weight: 600;
	}
	@media (max-width: 860px) {
		.hero-grid {
			grid-template-columns: minmax(0, 1fr);
			gap: 44px;
		}
	}
	@media (max-width: 640px) {
		.hero {
			padding: 48px 20px 60px;
		}
		.news {
			padding: 22px 20px;
		}
		.news a {
			margin-left: 0;
		}
	}
</style>
