import Component from "@glimmer/component";
import { service } from "@ember/service";
import { trustHTML } from "@ember/template";
import { themePrefix } from "virtual:theme";
import { block } from "discourse/blocks";
import { bind } from "discourse/lib/decorators";
import DAsyncContent from "discourse/ui-kit/d-async-content";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import dReplaceEmoji from "discourse/ui-kit/helpers/d-replace-emoji";
import { i18n } from "discourse-i18n";

@block("theme:pulse:trending-topics", {
  description: "Displays trending/hot topics",
  args: {
    title: { type: "string" },
    icon: { type: "string" },
    count: { type: "number", default: 5 },
    filter: { type: "string", default: "hot" },
  },
})
export default class BlockTrendingTopics extends Component {
  @service store;

  @bind
  async fetchTopics() {
    const count = this.args?.count || 5;
    const filter = this.args?.filter || "hot";

    const topicList = await this.store.findFiltered("topicList", { filter });

    if (!topicList.topics?.length) {
      return null;
    }

    return topicList.topics.slice(0, count);
  }

  <template>
    <DAsyncContent @asyncData={{this.fetchTopics}}>
      <:loading>
        <div class="block-trending-topics__loading">
          <div class="spinner small"></div>
        </div>
      </:loading>

      <:content as |topics|>
        <div class="block-trending-topics__layout">
          <h3 class="block-sidebar__title">
            {{#if @icon}}{{dIcon @icon}}{{/if}}
            {{i18n (themePrefix @title)}}
          </h3>
          <div class="block-trending-topics__list">
            {{#each topics as |topic|}}
              <a
                class="block-trending-topics__topic"
                href="/t/{{topic.slug}}/{{topic.id}}"
              >
                <span class="block-trending-topics__topic-title">
                  {{trustHTML (dReplaceEmoji topic.title)}}
                </span>
                <span class="block-trending-topics__topic-replies">
                  {{topic.replyCount}}
                </span>
              </a>
            {{/each}}
          </div>
        </div>
      </:content>
    </DAsyncContent>
  </template>
}
