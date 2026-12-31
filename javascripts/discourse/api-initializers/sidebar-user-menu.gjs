import { settings } from "virtual:theme";
import { apiInitializer } from "discourse/lib/api";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import SidebarUserMenu from "../components/sidebar-user-menu";

// Moves identity and account actions from the header to the bottom of the
// sidebar. The header's user menu keeps notifications only: its avatar gives
// way to a bell. The styles that go with it are in sidebar-user-menu.scss,
// behind the same setting.
export default apiInitializer((api) => {
  if (!settings.sidebar_user_menu) {
    return;
  }

  api.renderInOutlet("after-sidebar-sections", SidebarUserMenu);
  api.renderInOutlet(
    "user-dropdown-notifications__before",
    <template>{{dIcon "bell"}}</template>
  );
});
