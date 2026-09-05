import { apiInitializer } from "discourse/lib/api";
import dIcon from "discourse/ui-kit/helpers/d-icon";

// The header's user menu is notifications only: the avatar gives way to a
// bell, and header.scss hides the profile tab. Identity, status and account
// actions live in the sidebar.
export default apiInitializer((api) => {
  api.renderInOutlet(
    "user-dropdown-notifications__before",
    <template>{{dIcon "bell" class="header-notifications-icon"}}</template>
  );
});
