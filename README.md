# Discovery

A clean community theme for Discourse: a cockpit sidebar on the left, a notifications-only header, and a configurable discovery sidebar on the right.

Built on the Blocks API and core sidebar sections:

- **Cockpit sidebar** — new topic button, quick actions (new, messages, drafts, bookmarks), site, chat and staff sections, and a collapsible identity group at the bottom (profile, presence, status and core's account actions; the header keeps notifications only). Turn off `sidebar_user_menu` to keep the user menu in the header.
- **Discovery sidebar** — provided by the Discovery Sidebar theme component (space, leaderboard and resource panels). Install it alongside Discovery; the theme restyles it through its `--tc-DiscoverySidebar-*` tokens and widens the page while a panel renders.
- **Full-width layout** with a persistent header logo.
