import { apiInitializer } from "discourse/lib/api";
import SidebarUser from "../components/sidebar-user";

export default apiInitializer((api) => {
  api.renderInOutlet("after-sidebar-sections", SidebarUser);
});
