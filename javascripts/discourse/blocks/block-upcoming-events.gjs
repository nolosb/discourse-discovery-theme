import Component from "@glimmer/component";
import { themePrefix } from "virtual:theme";
import { block } from "discourse/blocks";
import { ajax } from "discourse/lib/ajax";
import { bind } from "discourse/lib/decorators";
import { or } from "discourse/truth-helpers";
import DAsyncContent from "discourse/ui-kit/d-async-content";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";

@block("theme:feed:upcoming-events", {
  description: "Displays upcoming events from discourse-post-event plugin",
  args: {
    title: { type: "string" },
    icon: { type: "string" },
    count: { type: "number", default: 3 },
  },
})
export default class BlockUpcomingEvents extends Component {
  @bind
  async fetchEvents() {
    const count = this.args?.count || 3;
    const results = await ajax("discourse-post-event/events");

    if (!results.events?.length) {
      return null;
    }

    return results.events.slice(0, count);
  }

  getMonth(startsAt) {
    return new Date(startsAt).toLocaleDateString("en", { month: "short" });
  }

  getDay(startsAt) {
    return new Date(startsAt).getDate();
  }

  <template>
    <DAsyncContent @asyncData={{this.fetchEvents}}>
      <:loading>
        <div class="block-upcoming-events__loading">
          <div class="spinner small"></div>
        </div>
      </:loading>

      <:empty>
        <div class="block-upcoming-events__empty">
          {{i18n (themePrefix "sidebar.upcoming_events.empty")}}
        </div>
      </:empty>

      <:content as |events|>
        <div class="block-upcoming-events__layout">
          <h3 class="block-sidebar__title">
            {{#if @icon}}{{dIcon @icon}}{{/if}}
            {{i18n (themePrefix @title)}}
          </h3>
          <div class="block-upcoming-events__list">
            {{#each events as |event|}}
              <a class="block-upcoming-events__event" href={{event.post.url}}>
                <span class="block-upcoming-events__date">
                  <span class="block-upcoming-events__month">
                    {{this.getMonth event.starts_at}}
                  </span>
                  <span class="block-upcoming-events__day">
                    {{this.getDay event.starts_at}}
                  </span>
                </span>
                <span class="block-upcoming-events__name">
                  {{or event.name event.post.topic.title}}
                </span>
              </a>
            {{/each}}
          </div>
        </div>
      </:content>
    </DAsyncContent>
  </template>
}
