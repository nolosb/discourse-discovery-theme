import { apiInitializer } from "discourse/lib/api";
import BlockNewTopic from "../blocks/block-new-topic";

export default apiInitializer((api) => {
  api.renderBlocks("sidebar-blocks", [
    {
      block: BlockNewTopic,
      id: "new-topic",
      args: { placement: "sidebar" },
      conditions: [
        { type: "user", loggedIn: true },
        { not: { type: "route", pages: ["ADMIN_PAGES"] } },
      ],
    },
  ]);
});
