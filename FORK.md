# Grocery-mode fork

This fork of [Anneo22/ticktick-garmin-app](https://github.com/Anneo22/ticktick-garmin-app) turns a TickTick list into a quick shopping list on the watch. Branch: `grocery-mode`.

## What changed

**Relay (`relay/src/index.ts`)**
- `view=project` returns tasks in TickTick's own order: sections by column `sortOrder`, then tasks by `sortOrder` within each section. Each task carries a `section` name. Tasks without a known column go under "Not Sectioned" (or "Other"). Projects without sections keep the upstream order.
- A project page holds 60 tasks instead of 20, so an idle refresh never cuts off the list you're scrolling.
- Optional `STRIP_EMOJI=true` variable: removes emoji from list, section and task names, for watches whose fonts can't draw them.

**Watch**
- **Shopping-list layout** in any project: section headers, rows that follow the round screen's edge, and a footer showing how many items are left.
- **One tap / START checks an item off.** The item disappears right away. BACK (or tapping the footer) within 3 s undoes it. The completion is only sent once 3 s pass without another check-off. Other views keep the original two-step confirmation.
- **Updates**: queued check-offs are sent through the existing offline queue (idempotent, FIFO, now up to 30 items), and the list is fetched again right after. While the app is open it also refreshes every 30 s when idle, and retries queued items every 10 s when the phone is out of reach. Items waiting in the queue stay hidden when a refresh comes in.
- **Remembers the last opened list.** The app launches straight into it and shows the cached copy until the first sync finishes.

## Setup (own relay)

1. Register an app at <https://developer.ticktick.com> with the redirect URI `https://<your-worker>/v1/oauth/callback`.
2. In `relay/`: `npx wrangler d1 create ticktick-garmin`. Put your `database_id` in `wrangler.toml`, then run `npx wrangler d1 migrations apply ticktick-garmin --remote`.
3. Add the secrets with `npx wrangler secret put …`:
   - `TICKTICK_CLIENT_ID`
   - `TICKTICK_CLIENT_SECRET`
   - `TICKTICK_REDIRECT_URI`
   - `TOKEN_ENCRYPTION_KEY` (32 random bytes, base64url: `node -e "console.log(require('crypto').randomBytes(32).toString('base64url'))"`)
   - `PAIRING_VERIFICATION_URL` (`https://<your-worker>/pair`)
4. `npx wrangler deploy`.
5. Set `RELAY_URL` in `watch/source/RelayClient.mc` (and `allowed_origin` in `scripts/check-public-leaks.sh`) to your worker URL.
6. Build for `fenix7` in VS Code (Monkey C extension), sideload the `.prg` to `GARMIN/APPS`, pair, then open Lists → Dagligvarer once.

## Status

The relay changes are covered by tests (`npm --prefix relay test`, 45 passing). The watch builds for fenix7 and the Connect IQ unit tests pass on the Fenix 8 simulator (89, including `watch/tests/ShoppingModeTests.mc`). Tap/select ordering and drag scrolling still need checking on a real watch.
