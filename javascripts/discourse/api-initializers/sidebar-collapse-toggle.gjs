import { apiInitializer } from "discourse/lib/api";
import SidebarCollapseToggle from "../components/sidebar-collapse-toggle";

export default apiInitializer((api) => {
  api.renderInOutlet("before-sidebar-sections", SidebarCollapseToggle);
});
