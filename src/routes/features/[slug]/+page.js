import { error } from '@sveltejs/kit';
import { FEATURES } from '$lib/features.js';

export const entries = () => FEATURES.map(({ slug }) => ({ slug }));

export function load({ params }) {
	const i = FEATURES.findIndex((f) => f.slug === params.slug);
	if (i < 0) error(404, 'No such feature page');
	return { feature: FEATURES[i], next: FEATURES[(i + 1) % FEATURES.length] };
}
