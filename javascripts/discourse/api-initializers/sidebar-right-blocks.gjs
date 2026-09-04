import { apiInitializer } from "discourse/lib/api";
import BlockCommunityStats from "../blocks/block-community-stats";
import BlockTopContributors from "../blocks/block-top-contributors";
import BlockTrendingTopics from "../blocks/block-trending-topics";
import BlockUpcomingEvents from "../blocks/block-upcoming-events";

export default apiInitializer((api) => {
  api.addCardClickListenerSelector(".sidebar-right");

  api.renderBlocks("sidebar-right", [
    {
      block: BlockUpcomingEvents,
      id: "sidebar-upcoming-events",
      args: {
        title: "sidebar.upcoming_events.title",
        icon: "calendar",
        count: 3,
      },
      conditions: {
        type: "setting",
        name: "discourse_post_event_enabled",
        enabled: true,
      },
    },
    {
      block: BlockTrendingTopics,
      id: "sidebar-trending-topics",
      args: {
        title: "sidebar.trending_topics.title",
        icon: "fire",
        count: 5,
        filter: "hot",
      },
    },
    {
      block: BlockTopContributors,
      id: "sidebar-top-contributors",
      args: {
        title: "sidebar.top_contributors.title",
        icon: "trophy",
        count: 5,
        period: "all",
      },
      conditions: {
        type: "setting",
        name: "enable_user_directory",
        enabled: true,
      },
    },
    {
      block: BlockCommunityStats,
      id: "sidebar-community-stats",
      args: {
        title: "sidebar.community_stats.title",
        icon: "chart-bar",
      },
    },
  ]);
});
