/* The public demo's shared login, and the house rules for it.
 *
 * These are deliberately in one file: the account lives on the demo server and
 * is created by hand there, so when it is rotated this is the only thing the
 * site has to change. Nothing here is a secret — the whole point is that
 * everyone gets the same one — but it is still the admin account, which is why
 * RULES says so first and loudest.
 */

export const DEMO_URL = 'https://demo.tapedeck.cc';

export const ACCOUNT = {
	username: 'demo',
	password: 'platter-tape-reel-3083'
};

/* The time the whole database is dropped and rebuilt, as the server runs it.
 * The timer names the zone rather than an offset, so it stays 02:00 local
 * through both CET and CEST — which is why this does not say "CET". */
export const RESET_AT = '02:00 Berlin time';

export const RULES = [
	{
		n: 1,
		tone: 'warn',
		title: 'Never connect a real account to this login',
		body: 'Everyone shares it. A Last.fm token or Plex password you enter here is readable by strangers.'
	},
	{
		n: 2,
		tone: 'do',
		title: 'Make your own account to try things',
		body: 'Open Users, add yourself, and sign in as that. It’s still a public server, so keep real passwords out of it.'
	},
	{
		n: 3,
		tone: 'do',
		title: 'Then just leave',
		body: `Everything is wiped and rebuilt at ${RESET_AT} every night.`
	}
];
