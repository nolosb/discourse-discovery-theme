import Component from "@glimmer/component";
import { action } from "@ember/object";
import { getOwner } from "@ember/owner";
import { service } from "@ember/service";
import Category from "discourse/models/category";
import DButton from "discourse/ui-kit/d-button";
import { i18n } from "discourse-i18n";

export default class HeaderNewTopicButton extends Component {
  @service composer;
  @service currentUser;
  @service router;

  get topic() {
    return this.router.currentRouteName.includes("topic")
      ? getOwner(this).lookup("controller:topic")
      : null;
  }

  get userHasDraft() {
    return this.currentUser?.get("has_topic_draft");
  }

  get currentTag() {
    if (this.router.currentRoute.attributes?.tag?.name) {
      return [
        this.router.currentRoute.attributes?.tag?.name,
        ...(this.router.currentRoute.attributes?.additionalTags ?? []),
      ]
        .filter(Boolean)
        .filter((t) => !["none", "all"].includes(t))
        .join(",");
    } else {
      return this.topic?.model?.tags?.map((t) => t.name).join(",");
    }
  }

  get currentCategory() {
    return (
      this.router.currentRoute.attributes?.category ||
      (this.topic?.model?.category_id
        ? Category.findById(this.topic?.model?.category_id)
        : null)
    );
  }

  get buttonLabel() {
    return this.userHasDraft ? i18n("topic.open_draft") : i18n("topic.create");
  }

  @action
  createTopic() {
    this.composer.openNewTopic({
      preferDraft: true,
      category: this.currentCategory,
      tags: this.currentTag,
    });
  }

  <template>
    {{#if this.currentUser}}
      <li class="header-dropdown-toggle header-new-topic">
        <DButton
          @action={{this.createTopic}}
          @translatedLabel={{this.buttonLabel}}
          @icon="plus"
          id="header-create-topic"
          class="btn-primary header-create-topic"
        />
      </li>
    {{/if}}
  </template>
}
