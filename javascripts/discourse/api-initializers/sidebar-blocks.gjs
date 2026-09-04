import { apiInitializer } from "discourse/lib/api";
import BlockQuickActions from "../blocks/block-quick-actions";
import BlockUser from "../blocks/block-user";

export default apiInitializer((api) => {
  api.renderBlocks("sidebar-blocks", [
    {
      block: BlockUser,
      id: "user",
      args: { placement: "sidebar" },
      conditions: {
        not: { type: "route", pages: ["ADMIN_PAGES"] },
      },
    },
    {
      block: BlockQuickActions,
      id: "quick-actions",
      args: { placement: "sidebar" },
      conditions: [
        { type: "user", loggedIn: true },
        { not: { type: "route", pages: ["ADMIN_PAGES"] } },
      ],
    },
  ]);
});
