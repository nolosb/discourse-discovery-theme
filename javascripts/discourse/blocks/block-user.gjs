import Component from "@glimmer/component";
import { service } from "@ember/service";
import { settings, themePrefix } from "virtual:theme";
import { block } from "discourse/blocks";
import routeAction from "discourse/helpers/route-action";
import getURL from "discourse/lib/get-url";
import DButton from "discourse/ui-kit/d-button";
import DUserAvatar from "discourse/ui-kit/d-user-avatar";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import dNumber from "discourse/ui-kit/helpers/d-number";
import { i18n } from "discourse-i18n";
import { instancesFor } from "../lib/block-instances";

// The top of the left sidebar: who you are. Avatar, name and username link
// to the profile; a meta line carries the user's title and unread
// notifications. Anonymous visitors get login and signup in the same slot.
// Identity only: quick actions are their own block.
@block("theme:pulse:user", {
  description: "The current user's avatar, name, title and notifications",
  args: {
    placement: { type: "string", enum: ["sidebar"], required: true },
  },
})
export default class BlockUser extends Component {
  @service currentUser;
  @service discovery;
  @service siteSettings;

  get config() {
    return instancesFor(settings.user, {
      placement: this.args.placement,
      category: this.discovery.category,
    })[0];
  }

  get user() {
    return this.currentUser;
  }

  get primaryName() {
    if (this.siteSettings.prioritize_username_in_ux || !this.user.name) {
      return this.user.username;
    }
    return this.user.name;
  }

  get secondaryName() {
    if (this.siteSettings.prioritize_username_in_ux) {
      return this.user.name;
    }
    return this.user.name ? this.user.username : null;
  }

  get title() {
    return this.config?.show_title ? this.user.title : null;
  }

  get unreadCount() {
    return this.config?.show_notifications
      ? this.user.all_unread_notifications_count
      : 0;
  }

  get notificationsUrl() {
    return getURL(`/u/${this.user.username_lower}/notifications`);
  }

  get canSignUp() {
    return (
      this.siteSettings.allow_new_registrations &&
      !this.siteSettings.invite_only &&
      !this.siteSettings.enable_discourse_connect
    );
  }

  <template>
    {{#if this.config}}
      {{#if this.user}}
        <div class="block-user">
          <a class="block-user__identity" href={{this.user.path}}>
            <DUserAvatar
              @user={{this.user}}
              @size="medium"
              @hideTitle={{true}}
              class="block-user__avatar"
            />
            <span class="block-user__names">
              <span class="block-user__name">{{this.primaryName}}</span>
              {{#if this.secondaryName}}
                <span class="block-user__username">{{this.secondaryName}}</span>
              {{/if}}
            </span>
          </a>

          {{#if (or this.title this.unreadCount)}}
            <div class="block-user__meta">
              {{#if this.title}}
                <span class="block-user__title">{{this.title}}</span>
              {{/if}}
              {{#if this.unreadCount}}
                <a
                  class="block-user__notifications"
                  href={{this.notificationsUrl}}
                >
                  {{dIcon "bell"}}
                  {{i18n
                    (themePrefix "user.unread_notifications")
                    count=(dNumber this.unreadCount)
                  }}
                </a>
              {{/if}}
            </div>
          {{/if}}
        </div>
      {{else}}
        <div class="block-user --anonymous">
          <DButton
            @action={{routeAction "showLogin"}}
            @icon="right-to-bracket"
            @label={{themePrefix "user.log_in"}}
            class="btn-primary block-user__login"
          />
          {{#if this.canSignUp}}
            <DButton
              @action={{routeAction "showCreateAccount"}}
              @icon="user-plus"
              @label={{themePrefix "user.sign_up"}}
              class="btn-default block-user__signup"
            />
          {{/if}}
        </div>
      {{/if}}
    {{/if}}
  </template>
}

function or(a, b) {
  return a || b;
}
