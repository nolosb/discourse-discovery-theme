import Component from "@glimmer/component";
import { service } from "@ember/service";
import { themePrefix } from "virtual:theme";
import { block } from "discourse/blocks";
import { ajax } from "discourse/lib/ajax";
import { bind } from "discourse/lib/decorators";
import { or } from "discourse/truth-helpers";
import DAsyncContent from "discourse/ui-kit/d-async-content";
import dAvatar from "discourse/ui-kit/helpers/d-avatar";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import dNumber from "discourse/ui-kit/helpers/d-number";
import { i18n } from "discourse-i18n";

@block("theme:pulse:top-contributors", {
  description: "Displays top contributors by likes received",
  args: {
    title: { type: "string" },
    icon: { type: "string" },
    count: { type: "number", default: 5 },
    period: { type: "string", default: "weekly" },
  },
})
export default class BlockTopContributors extends Component {
  @service siteSettings;

  @bind
  async fetchContributors() {
    const count = this.args?.count || 5;
    const period = this.args?.period || "weekly";

    const result = await ajax("/directory_items.json", {
      data: {
        period,
        order: "likes_received",
      },
    });

    if (!result.directory_items?.length) {
      return null;
    }

    return result.directory_items.slice(0, count).map((item) => ({
      ...item.user,
      likes_received: item.likes_received,
    }));
  }

  <template>
    <DAsyncContent @asyncData={{this.fetchContributors}}>
      <:loading>
        <div class="block-top-contributors__loading">
          <div class="spinner small"></div>
        </div>
      </:loading>

      <:content as |users|>
        <div class="block-top-contributors__layout">
          <h3 class="block-sidebar__title">
            {{#if @icon}}{{dIcon @icon}}{{/if}}
            {{i18n (themePrefix @title)}}
          </h3>
          <div class="block-top-contributors__list">
            {{#each users as |user|}}
              <div
                class="block-top-contributors__user"
                role="button"
                data-user-card={{user.username}}
              >
                {{dAvatar user imageSize="small"}}
                <span class="block-top-contributors__name">
                  {{#if this.siteSettings.prioritize_username_in_ux}}
                    {{user.username}}
                  {{else}}
                    {{or user.name user.username}}
                  {{/if}}
                </span>
                <span class="block-top-contributors__score">
                  {{dIcon "heart"}}
                  {{dNumber user.likes_received}}

                </span>
              </div>
            {{/each}}
          </div>
        </div>
      </:content>
    </DAsyncContent>
  </template>
}
