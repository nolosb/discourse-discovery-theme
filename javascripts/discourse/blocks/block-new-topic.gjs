import Component from "@glimmer/component";
import { action } from "@ember/object";
import { service } from "@ember/service";
import { settings } from "virtual:theme";
import { block } from "discourse/blocks";
import DButton from "discourse/ui-kit/d-button";
import { i18n } from "discourse-i18n";
import { instancesFor } from "../lib/block-instances";

// The one primary action of the cockpit, standing apart at the top: opens
// the composer with the current category and tags, or the open draft.
@block("theme:discovery:new-topic", {
  description: "The new topic button at the top of the left sidebar",
  args: {
    placement: { type: "string", enum: ["sidebar"], required: true },
  },
})
export default class BlockNewTopic extends Component {
  @service composer;
  @service currentUser;
  @service discovery;
  @service router;

  get config() {
    return instancesFor(settings.new_topic, {
      placement: this.args.placement,
      category: this.discovery.category,
    })[0];
  }

  get label() {
    return this.currentUser.has_topic_draft
      ? i18n("topic.open_draft")
      : i18n("topic.create");
  }

  get currentTags() {
    const attributes = this.router.currentRoute?.attributes;
    const tags = [attributes?.tag?.name, ...(attributes?.additionalTags ?? [])]
      .filter(Boolean)
      .filter((t) => !["none", "all"].includes(t));
    return tags.length ? tags.join(",") : undefined;
  }

  @action
  createTopic() {
    this.composer.openNewTopic({
      preferDraft: true,
      category: this.discovery.category,
      tags: this.currentTags,
    });
  }

  <template>
    {{#if this.config}}
      {{#if this.currentUser}}
        <div class="block-new-topic">
          <DButton
            @action={{this.createTopic}}
            @icon="plus"
            @translatedLabel={{this.label}}
            @translatedTitle={{this.label}}
            class="btn-primary block-new-topic__button"
          />
        </div>
      {{/if}}
    {{/if}}
  </template>
}
