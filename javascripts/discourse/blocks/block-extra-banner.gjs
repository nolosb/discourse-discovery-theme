import Component from "@glimmer/component";
import { service } from "@ember/service";
import { themePrefix } from "virtual:theme";
import { block } from "discourse/blocks";
import bodyClass from "discourse/helpers/body-class";
import { i18n } from "discourse-i18n";

const ROUTE_CONFIG = {
  "discovery.latest": { name: "latest" },
  "discovery.top": { name: "top" },
  "discovery.hot": { name: "hot" },
  "discovery.unread": { name: "unread" },
  "discovery.new": { name: "new" },
  "discovery.unseen": { name: "unseen" },
  "discovery.bookmarks": { name: "bookmarks" },
  "discovery.categories": { name: "categories" },
  "tags.index": { name: "tags" },
};

@block("theme:pulse:extra-banner", {
  description: "Displays route-specific banners with title and description",
})
export default class BlockExtraBanner extends Component {
  @service router;

  get currentRoute() {
    return this.router.currentRouteName;
  }

  get routeConfig() {
    return ROUTE_CONFIG[this.currentRoute];
  }

  get showOnRoute() {
    return Boolean(this.routeConfig);
  }

  get simpleRouteName() {
    return this.routeConfig?.name || "";
  }

  get bannerTitle() {
    if (!this.showOnRoute) {
      return "";
    }
    return i18n(themePrefix(`extra_banners.${this.simpleRouteName}.title`));
  }

  get bannerDescription() {
    if (!this.showOnRoute) {
      return "";
    }
    return i18n(
      themePrefix(`extra_banners.${this.simpleRouteName}.description`)
    );
  }

  <template>
    {{#if this.showOnRoute}}
      {{bodyClass "has-extra-banner"}}
      <div class="block-extra-banner__layout --{{this.simpleRouteName}}">
        <h1 class="block-extra-banner__title">{{this.bannerTitle}}</h1>
        <p
          class="block-extra-banner__description"
        >{{this.bannerDescription}}</p>
      </div>
    {{/if}}
  </template>
}
