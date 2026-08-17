import { apiInitializer } from "discourse/lib/api";
import BlockExtraBanner from "../blocks/block-extra-banner";

export default apiInitializer((api) => {
  api.renderBlocks("main-outlet-blocks", [
    {
      block: BlockExtraBanner,
      id: "extra-banner",
      conditions: [
        {
          type: "route",
          pages: ["TOP_MENU"],
          urls: ["/tags"],
        },
      ],
    },
  ]);
});
