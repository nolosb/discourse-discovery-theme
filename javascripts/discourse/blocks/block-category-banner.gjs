import Component from "@glimmer/component";
import { service } from "@ember/service";
import { trustHTML } from "@ember/template";
import { block } from "discourse/blocks";
import bodyClass from "discourse/helpers/body-class";
import Category from "discourse/models/category";
import dCategoryBadge from "discourse/ui-kit/helpers/d-category-badge";
import dIcon from "discourse/ui-kit/helpers/d-icon";

@block("theme:pulse:category-banner", {
  description: "Displays a plain category banner with title and excerpt",
})
export default class BlockCategoryBanner extends Component {
  @service router;

  // `currentRoute` is tracked, so this recomputes on navigation
  get category() {
    const slug = this.router.currentRoute?.params?.category_slug_path_with_id;
    return slug ? Category.findBySlugPathWithID(slug) : null;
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
      <div class="block-category-banner__layout">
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
