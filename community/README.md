# NutPass community

**Status: prototype.** The People tab in the trial app works fully on one phone. Sign-in codes appear on screen and nothing is sent to a server.

## What it does
- **Sign in with an email code** (6 digits, lasts 10 minutes, 5 tries, 5 codes an hour). Nickname, 18+ and rules consent. Allergies saved to the account only if the person opts in. Delete account in one tap.
- **Place notes**: tick-box facts (peanut, tree nuts or coconut in dishes, shared wok or oil, allergen menu, staff checked with the kitchen, clean pan, card understood). Public summary reads like "2 NutPass users noted peanut in dishes here (Nov 2026)".
- **Private**: "I had a reaction" is saved on the phone only and never shared.
- **Auto filter** blocks "safe", "avoid", "poison", "nut-free", links, emails and phone numbers. Written comments wait for a person to approve them.
- **Report button** on every note. Two reports hide it until it's checked.
- **Cards**: "Did they understand?" by area, wording suggestions with "worked for me too" votes, and a native speaker check before a tip goes live.
- **Restaurants**: "I run this place" claim, checked by phone.
- **Review queue** for moderators (in the prototype, switch it on under People › Me).

## Going live (recommended: Supabase + Resend)
1. Create a Supabase project in the London region and run `schema.sql`.
2. Turn on email one-time codes in Supabase Auth and set Resend as the custom SMTP.
3. Replace the `COMM` functions in `index.html` with Supabase calls. The screens stay the same.
