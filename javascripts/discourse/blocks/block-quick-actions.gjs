import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import { service } from "@ember/service";
import { settings, themePrefix } from "virtual:theme";
import { block } from "discourse/blocks";
import getURL from "discourse/lib/get-url";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import dNumber from "discourse/ui-kit/helpers/d-number";
import { i18n } from "discourse-i18n";
import { instancesFor } from "../lib/block-instances";

const USER_DRAFTS_CHANGED_EVENT = "user-drafts:changed";

// The user's shortcuts: start a topic, pick up drafts, open bookmarks and
// messages. Counts follow core's sidebar links (draft count via the drafts
// event, message count via the PM tracking state). Logged-in users only.
@block("theme:pulse:quick-actions", {
  description: "New topic, drafts, bookmarks and messages for the current user",
  args: {
    placement: { type: "string", enum: ["sidebar"], required: true },
  },
})
export default class BlockQuickActions extends Component {
  @service appEvents;
  @service composer;
  @service currentUser;
  @service discovery;
  @service pmTopicTrackingState;
  @service router;
  @service siteSettings;

  @tracked draftCount = this.currentUser?.draft_count ?? 0;

  constructor() {
    super(...arguments);
    this.appEvents.on(USER_DRAFTS_CHANGED_EVENT, this, this.updateDraftCount);
  }

  willDestroy() {
    super.willDestroy(...arguments);
    this.appEvents.off(USER_DRAFTS_CHANGED_EVENT, this, this.updateDraftCount);
  }

  get config() {
    return instancesFor(settings.quick_actions, {
      placement: this.args.placement,
      category: this.discovery.category,
    })[0];
  }

  get user() {
    return this.currentUser;
  }

  get newTopicLabel() {
    return this.user.has_topic_draft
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

  get draftsUrl() {
    return getURL(`/u/${this.user.username_lower}/activity/drafts`);
  }

  get bookmarksUrl() {
    return getURL(`/u/${this.user.username_lower}/activity/bookmarks`);
  }

  get messagesUrl() {
    return getURL(`/u/${this.user.username_lower}/messages`);
  }

  get showAssigned() {
    return (
      this.config?.show_assigned &&
      this.siteSettings.assign_enabled &&
      this.user.can_assign
    );
  }

  get assignedUrl() {
    return getURL(`/u/${this.user.username_lower}/activity/assigned`);
  }

  get showMessages() {
    return this.config?.show_messages && this.user.can_send_private_messages;
  }

  get unreadMessages() {
    return (
      this.pmTopicTrackingState.lookupCount("new", { inboxFilter: "user" }) +
      this.pmTopicTrackingState.lookupCount("unread", { inboxFilter: "user" })
    );
  }

  @action
  updateDraftCount() {
    this.draftCount = this.currentUser.draft_count ?? 0;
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
      {{#if this.user}}
        <ul class="block-quick-actions">
          {{#if this.config.show_new_topic}}
            <li class="block-quick-actions__item">
              <button
                type="button"
                class="block-quick-actions__link --new-topic"
                {{on "click" this.createTopic}}
              >
                <span class="block-quick-actions__icon">{{dIcon "plus"}}</span>
                <span
                  class="block-quick-actions__label"
                >{{this.newTopicLabel}}</span>
              </button>
            </li>
          {{/if}}

          {{#if this.config.show_drafts}}
            <li class="block-quick-actions__item">
              <a class="block-quick-actions__link" href={{this.draftsUrl}}>
                <span class="block-quick-actions__icon">{{dIcon
                    "pencil"
                  }}</span>
                <span class="block-quick-actions__label">{{i18n
                    (themePrefix "quick_actions.drafts")
                  }}</span>
                {{#if this.draftCount}}
                  <span class="block-quick-actions__count">{{dNumber
                      this.draftCount
                    }}</span>
                {{/if}}
              </a>
            </li>
          {{/if}}

          {{#if this.config.show_bookmarks}}
            <li class="block-quick-actions__item">
              <a class="block-quick-actions__link" href={{this.bookmarksUrl}}>
                <span class="block-quick-actions__icon">{{dIcon
                    "bookmark"
                  }}</span>
                <span class="block-quick-actions__label">{{i18n
                    (themePrefix "quick_actions.bookmarks")
                  }}</span>
              </a>
            </li>
          {{/if}}

          {{#if this.showMessages}}
            <li class="block-quick-actions__item">
              <a class="block-quick-actions__link" href={{this.messagesUrl}}>
                <span class="block-quick-actions__icon">{{dIcon
                    "envelope"
                  }}</span>
                <span class="block-quick-actions__label">{{i18n
                    (themePrefix "quick_actions.messages")
                  }}</span>
                {{#if this.unreadMessages}}
                  <span class="block-quick-actions__count">{{dNumber
                      this.unreadMessages
                    }}</span>
                {{/if}}
              </a>
            </li>
          {{/if}}

          {{#if this.showAssigned}}
            <li class="block-quick-actions__item">
              <a class="block-quick-actions__link" href={{this.assignedUrl}}>
                <span class="block-quick-actions__icon">{{dIcon
                    "user-plus"
                  }}</span>
                <span class="block-quick-actions__label">{{i18n
                    (themePrefix "quick_actions.assigned")
                  }}</span>
              </a>
            </li>
          {{/if}}
        </ul>
      {{/if}}
    {{/if}}
  </template>
}
