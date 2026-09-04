import { apiInitializer } from "discourse/lib/api";

const MAIN_PANEL = "main";
const CHAT_PANEL = "chat";

// Chat always gets its own sidebar panel with the switch button, whatever the
// site or user setting says: the left sidebar is the forum cockpit and chat
// sections do not belong in it. Chat re-applies its configured mode and panel
// when its route activates, deactivates and when the drawer closes, so the
// theme re-syncs after every page change: chat routes show the chat panel,
// everything else the main panel, always in separated mode.
export default apiInitializer((api) => {
  if (!api.container.lookup("service:site-settings").chat_enabled) {
    return;
  }

  const router = api.container.lookup("service:router");

  const syncSidebar = () => {
    const onChat = router.currentRouteName?.startsWith("chat");
    const panel = api.getSidebarPanel()?.key;

    if (onChat && panel !== CHAT_PANEL) {
      api.setSidebarPanel(CHAT_PANEL);
    } else if (!onChat && panel === CHAT_PANEL) {
      api.setSidebarPanel(MAIN_PANEL);
    }

    api.setSeparatedSidebarMode();
  };

  syncSidebar();
  api.onPageChange(syncSidebar);
});
