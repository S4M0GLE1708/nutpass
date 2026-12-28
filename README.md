# NutEase trial app

Private trial of NutEase (called NutPass until Dec 2026), the travel app for nut and coconut allergies.

- App: https://s4m0gle1708.github.io/nutpass/
- Demo website: https://s4m0gle1708.github.io/nutpass/website/

The app opens straight away (no passcode while Samuel is the only tester). The demo website still opens behind a simple passcode screen (`gate.js`). It keeps casual visitors and search engines out, but it is not strong security: this code is public on GitHub.

## What's live
- **Map and nearest hospital:** real places from Google Maps once a Google key is added in Setup.
- **Label and menu photos:** read for real by Claude once a Claude key is added in Setup. Rough guide only: it never says a food is safe.
- **Staff reply:** staff type your allergy back in their language and Claude puts it into English. A plain yes never counts as understanding, anything unclear shows as a no, and tap answers work with no signal. A spoken version is built but parked (`SPEAK` in `index.html`). Draft wording, not yet checked by native speakers.
- **Trip log:** one tap after a real scan or on a real place saves what the app said and what went wrong. Kept on the phone only, never in this repository.
- **Pens and pharmacy:** pen expiry and heat reminders, a daily carry-two check, and allergy tablet names by country. Sources are listed on the screen (checked 23 Dec 2026).

No API keys are stored in this code. Each person pastes their own keys in the app's Setup screen; they are kept on that phone only. Restrict the Google key to this site's address and set a monthly spend limit on the Claude key.

A guide, not a guarantee.
