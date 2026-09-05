# Pulse

A clean community theme for Discourse: a cockpit sidebar on the left, a notifications-only header, and a configurable discovery sidebar on the right.

Built on the Blocks API and core sidebar sections:

- **Cockpit sidebar** — new topic button, quick actions (new, messages, drafts, bookmarks), site, chat and staff sections, and a collapsible identity group at the bottom provided by the [Sidebar User Menu](https://github.com/nolosb/discourse-sidebar-user-menu) theme component (profile, presence, status and core's account actions; the header keeps notifications only).
- **Discovery sidebar** — provided by the [Discovery Sidebar](https://github.com/nolosb/discourse-discovery-sidebar) theme component (space, leaderboard and resource panels). Install it alongside Pulse; the theme restyles it through its `--tc-discoverySidebar-*` tokens and widens the page while a panel renders.
- **Full-width layout** with a persistent header logo.

## Development

```sh
pnpm install
pnpm lint
```
