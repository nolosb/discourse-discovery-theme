import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import { service } from "@ember/service";
import { settings, themePrefix } from "virtual:theme";
import DoNotDisturbModal from "discourse/components/modal/do-not-disturb";
import UserStatusModal from "discourse/components/modal/user-status";
import routeAction from "discourse/helpers/route-action";
import getURL from "discourse/lib/get-url";
import dAgeWithTooltip from "discourse/ui-kit/helpers/d-age-with-tooltip";
import dEmoji from "discourse/ui-kit/helpers/d-emoji";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";
import { instancesFor } from "../lib/block-instances";

// The account menu that unfolds under the profile: status, online and pause
// notifications as switches, preferences and log out. All mirror core's
// profile tab (same user option, same modals, same save actions).
export default class SidebarUserActions extends Component {
  @service currentUser;
  @service modal;
  @service siteSettings;
  @service userStatus;

  @tracked saving = false;

  get config() {
    return instancesFor(settings.user_actions, {
      placement: "sidebar",
      category: null,
    })[0];
  }

  get show() {
    return this.config && this.currentUser;
  }

  get showStatus() {
    return this.config.show_status && this.siteSettings.enable_user_status;
  }

  get isPresenceHidden() {
    return this.currentUser.get("user_option.hide_presence");
  }

  get isInDoNotDisturb() {
    return !!this.currentUser.do_not_disturb_until;
  }

  get preferencesUrl() {
    return getURL(`/u/${this.currentUser.username_lower}/preferences`);
  }

  @action
  setStatus() {
    this.modal.show(UserStatusModal, {
      model: {
        status: this.currentUser.status,
        pauseNotifications: this.currentUser.isInDoNotDisturb(),
        saveAction: (status, pauseNotifications) =>
          this.userStatus.set(status, pauseNotifications),
        deleteAction: () => this.userStatus.clear(),
      },
    });
  }

  @action
  togglePresence() {
    this.currentUser.set("user_option.hide_presence", !this.isPresenceHidden);
    this.currentUser.save(["hide_presence"]);
  }

  @action
  async toggleDoNotDisturb() {
    if (this.saving) {
      return;
    }
    if (this.currentUser.do_not_disturb_until) {
      this.saving = true;
      try {
        await this.currentUser.leaveDoNotDisturb();
      } finally {
        this.saving = false;
      }
    } else {
      this.modal.show(DoNotDisturbModal);
    }
  }

  <template>
    {{#if this.show}}
      <ul class="sidebar-user-actions">
        {{#if this.showStatus}}
          <li class="sidebar-user-actions__item">
            <button
              type="button"
              class="sidebar-user-actions__link --status
                {{if this.currentUser.status 'is-set'}}"
              title={{i18n "user_status.set_custom_status"}}
              {{on "click" this.setStatus}}
            >
              <span class="sidebar-user-actions__icon">
                {{#if this.currentUser.status}}
                  {{dEmoji this.currentUser.status.emoji}}
                {{else}}
                  {{dIcon "far-face-smile"}}
                {{/if}}
              </span>
              <span class="sidebar-user-actions__label">
                {{#if this.currentUser.status}}
                  {{this.currentUser.status.description}}
                  {{#if this.currentUser.status.ends_at}}
                    <span class="sidebar-user-actions__until">{{dAgeWithTooltip
                        this.currentUser.status.ends_at
                      }}</span>
                  {{/if}}
                {{else}}
                  {{i18n "user_status.set_custom_status"}}
                {{/if}}
              </span>
            </button>
          </li>
        {{/if}}

        {{#if this.config.show_presence}}
          <li class="sidebar-user-actions__item">
            <button
              type="button"
              class="sidebar-user-actions__link --presence
                {{unless this.isPresenceHidden 'is-on'}}"
              role="switch"
              aria-checked={{if this.isPresenceHidden "false" "true"}}
              {{on "click" this.togglePresence}}
            >
              <span class="sidebar-user-actions__icon">{{dIcon
                  "far-circle-dot"
                }}</span>
              <span class="sidebar-user-actions__label">{{i18n
                  "presence_toggle.online"
                }}</span>
              <span class="sidebar-user-actions__switch" aria-hidden="true">
                <span class="sidebar-user-actions__switch-knob"></span>
              </span>
            </button>
          </li>
        {{/if}}

        {{#if this.config.show_do_not_disturb}}
          <li class="sidebar-user-actions__item">
            <button
              type="button"
              class="sidebar-user-actions__link --do-not-disturb
                {{if this.isInDoNotDisturb 'is-on'}}"
              role="switch"
              aria-checked={{if this.isInDoNotDisturb "true" "false"}}
              disabled={{this.saving}}
              {{on "click" this.toggleDoNotDisturb}}
            >
              <span class="sidebar-user-actions__icon">{{dIcon "moon"}}</span>
              <span class="sidebar-user-actions__label">{{i18n
                  "pause_notifications.label"
                }}</span>
              <span class="sidebar-user-actions__switch" aria-hidden="true">
                <span class="sidebar-user-actions__switch-knob"></span>
              </span>
            </button>
          </li>
        {{/if}}

        {{#if this.config.show_preferences}}
          <li class="sidebar-user-actions__item">
            <a
              class="sidebar-user-actions__link --preferences"
              href={{this.preferencesUrl}}
            >
              <span class="sidebar-user-actions__icon">{{dIcon "gear"}}</span>
              <span class="sidebar-user-actions__label">{{i18n
                  (themePrefix "user_actions.preferences")
                }}</span>
            </a>
          </li>
        {{/if}}

        {{#if this.config.show_log_out}}
          <li class="sidebar-user-actions__item">
            <button
              type="button"
              class="sidebar-user-actions__link --log-out"
              {{on "click" (routeAction "logout")}}
            >
              <span class="sidebar-user-actions__icon">{{dIcon
                  "right-from-bracket"
                }}</span>
              <span class="sidebar-user-actions__label">{{i18n
                  "user.log_out"
                }}</span>
            </button>
          </li>
        {{/if}}
      </ul>
    {{/if}}
  </template>
}
