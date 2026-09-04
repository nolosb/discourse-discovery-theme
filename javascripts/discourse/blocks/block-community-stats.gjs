import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { action } from "@ember/object";
import didInsert from "@ember/render-modifiers/modifiers/did-insert";
import { themePrefix } from "virtual:theme";
import { block } from "discourse/blocks";
import { ajax } from "discourse/lib/ajax";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import dNumber from "discourse/ui-kit/helpers/d-number";
import { i18n } from "discourse-i18n";

@block("theme:pulse:community-stats", {
  description: "Displays community statistics",
  args: {
    title: { type: "string" },
    icon: { type: "string" },
  },
})
export default class BlockCommunityStats extends Component {
  @tracked stats = null;

  @action
  async fetchStats() {
    const result = await ajax("/about.json");
    this.stats = result.about.stats;
  }

  get members() {
    return this.stats?.users_count || 0;
  }

  get topics() {
    return this.stats?.topics_count || 0;
  }

  get activeUsers() {
    return this.stats?.active_users_30_days || 0;
  }

  <template>
    <div class="block-community-stats__layout" {{didInsert this.fetchStats}}>
      <h3 class="block-sidebar__title">
        {{#if @icon}}{{dIcon @icon}}{{/if}}
        {{i18n (themePrefix @title)}}
      </h3>
      {{#if this.stats}}
        <div class="block-community-stats__list">
          <div class="block-community-stats__row">
            <span class="block-community-stats__label">{{i18n
                (themePrefix "sidebar.community_stats.members")
              }}</span>
            <span class="block-community-stats__value">{{dNumber
                this.members
              }}</span>
          </div>
          <div class="block-community-stats__row">
            <span class="block-community-stats__label">{{i18n
                (themePrefix "sidebar.community_stats.active_users")
              }}</span>
            <span class="block-community-stats__value">{{dNumber
                this.activeUsers
              }}</span>
          </div>
          <div class="block-community-stats__row">
            <span class="block-community-stats__label">{{i18n
                (themePrefix "sidebar.community_stats.topics")
              }}</span>
            <span class="block-community-stats__value">{{dNumber
                this.topics
              }}</span>
          </div>
        </div>
      {{/if}}
    </div>
  </template>
}
