import Component from "@glimmer/component";
import { service } from "@ember/service";
import { trustHTML } from "@ember/template";
import { block } from "discourse/blocks";
import bodyClass from "discourse/helpers/body-class";
import dCategoryBadge from "discourse/ui-kit/helpers/d-category-badge";
import dIcon from "discourse/ui-kit/helpers/d-icon";

// Page title and excerpt of the current category. Reads the category from
// the discovery service, like the sidebar blocks.
@block("theme:pulse:category-banner", {
  description: "Displays a plain category banner with title and excerpt",
})
export default class BlockCategoryBanner extends Component {
  @service discovery;

  get category() {
    return this.discovery.category;
  }

  get showCategoryIcon() {
    const hasIcon = this.category.style_type === "icon" && this.category.icon;
    const hasEmoji =
      this.category.style_type === "emoji" && this.category.emoji;
    return !!(hasIcon || hasEmoji);
  }

  get categoryNameBadge() {
    return dCategoryBadge(this.category, { allowUncategorized: true });
  }

  <template>
    {{#if this.category}}
      {{bodyClass "has-category-banner"}}
      <div class="block-category-banner">
        <h1 class="block-category-banner__title">
          {{#if this.showCategoryIcon}}
            {{this.categoryNameBadge}}
          {{else}}
            {{#if this.category.read_restricted}}
              {{dIcon "lock"}}
            {{/if}}
            {{this.category.name}}
          {{/if}}
        </h1>
        {{#if this.category.description_excerpt}}
          <p class="block-category-banner__description">
            {{trustHTML this.category.description_excerpt}}
          </p>
        {{/if}}
      </div>
    {{/if}}
  </template>
}
