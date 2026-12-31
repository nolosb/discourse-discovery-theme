import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import { service } from "@ember/service";
import { themePrefix } from "virtual:theme";
import routeAction from "discourse/helpers/route-action";
import { ajax } from "discourse/lib/ajax";
import getURL from "discourse/lib/get-url";
import DButton from "discourse/ui-kit/d-button";
import DUserAvatar from "discourse/ui-kit/d-user-avatar";
import dEmoji from "discourse/ui-kit/helpers/d-emoji";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";

const BADGE_TYPES = { 1: "gold", 2: "silver", 3: "bronze" };
const MAX_BADGES = 3;

// The profile part of the group. Closed: avatar, name and the status line.
// Open: featured badges take the status line's place. The dot on the avatar
// toggles presence. Visitors get login and signup in the same slot.
export default class SidebarUserMenuProfile extends Component {
  @service currentUser;
  @service site;
  @service siteSettings;

  // what the current user payload lacks: featured badges and badge count
  @tracked badges = [];
  @tracked badgeCount = 0;

  constructor() {
    super(...arguments);
    if (this.currentUser) {
      this.loadBadges();
    }
  }

  async loadBadges() {
    try {
      const { user, badges, user_badges } = await ajax(
        `/u/${this.currentUser.username_lower}.json`
      );
      const badgesById = new Map(badges?.map((badge) => [badge.id, badge]));

      this.badges = (user.featured_user_badge_ids ?? [])
        .map((id) => user_badges?.find((userBadge) => userBadge.id === id))
        .map((userBadge) => badgesById.get(userBadge?.badge_id))
        .filter(Boolean)
        .slice(0, MAX_BADGES)
        .map((badge) => ({
          id: badge.id,
          name: badge.name,
          icon: badge.icon,
          imageUrl: badge.image_url,
          type: BADGE_TYPES[badge.badge_type_id] ?? "bronze",
          url: getURL(`/badges/${badge.id}/${badge.slug}`),
        }));
      this.badgeCount = user.badge_count ?? 0;
    } catch {
      // the profile reads fine without badges
    }
  }

  get moreBadges() {
    return Math.max(this.badgeCount - this.badges.length, 0);
  }

  get badgesUrl() {
    return getURL(`/u/${this.currentUser.username_lower}/badges`);
  }

  // the name whenever there is one; the username only as the fallback
  get primaryName() {
    return this.currentUser.name || this.currentUser.username;
  }

  // title first; trust level as the fallback so there is something on every
  // site
  get title() {
    if (this.currentUser.title) {
      return this.currentUser.title;
    }
    // core's trust level names are lowercase ("leader"); read as a title here
    const level = this.currentUser.trustLevel?.name;
    return level ? level.charAt(0).toUpperCase() + level.slice(1) : null;
  }

  get isPresenceHidden() {
    return this.currentUser.get("user_option.hide_presence");
  }

  get presenceTitle() {
    return this.isPresenceHidden
      ? i18n("presence_toggle.offline")
      : i18n("presence_toggle.online");
  }

  // mirrors core's application controller
  get canSignUp() {
    return (
      !this.site.isReadOnly &&
      !this.siteSettings.invite_only &&
      this.siteSettings.allow_new_registrations &&
      !this.siteSettings.enable_discourse_connect
    );
  }

  @action
  togglePresence() {
    this.currentUser.set("user_option.hide_presence", !this.isPresenceHidden);
    this.currentUser.save(["hide_presence"]);
  }

  <template>
    {{#if this.currentUser}}
      <div class="sidebar-user-menu-profile">
        <span class="sidebar-user-menu-profile__avatar-wrap">
          <DUserAvatar
            @user={{this.currentUser}}
            @size="large"
            @hideTitle={{true}}
            @href={{this.currentUser.path}}
            @ariaLabel={{this.primaryName}}
            class="sidebar-user-menu-profile__avatar"
          />
          <button
            type="button"
            class="sidebar-user-menu-profile__presence
              {{unless this.isPresenceHidden 'is-on'}}"
            title={{this.presenceTitle}}
            aria-label={{i18n "presence_toggle.online"}}
            aria-pressed={{if this.isPresenceHidden "false" "true"}}
            data-sidebar-keep-open
            {{on "click" this.togglePresence}}
          ></button>
        </span>

        <div class="sidebar-user-menu-profile__text">
          <a
            class="sidebar-user-menu-profile__names"
            href={{this.currentUser.path}}
          >
            <span
              class="sidebar-user-menu-profile__name"
            >{{this.primaryName}}</span>
            {{#if this.title}}
              <span
                class="sidebar-user-menu-profile__title"
              >{{this.title}}</span>
            {{/if}}
          </a>

          {{#if @expanded}}
            {{#if this.badges.length}}
              <ul class="sidebar-user-menu-profile__badges">
                {{#each this.badges key="id" as |badge|}}
                  <li class="sidebar-user-menu-profile__badge --{{badge.type}}">
                    <a
                      href={{badge.url}}
                      title={{badge.name}}
                      aria-label={{badge.name}}
                    >
                      {{#if badge.imageUrl}}
                        <img src={{badge.imageUrl}} alt="" />
                      {{else}}
                        {{dIcon badge.icon}}
                      {{/if}}
                    </a>
                  </li>
                {{/each}}
                {{#if this.moreBadges}}
                  <li class="sidebar-user-menu-profile__badge --more">
                    <a href={{this.badgesUrl}}>+{{this.moreBadges}}</a>
                  </li>
                {{/if}}
              </ul>
            {{/if}}
          {{else}}
            <span
              class="sidebar-user-menu-profile__summary
                {{if this.currentUser.status 'is-set'}}"
            >
              <span
                class="sidebar-user-menu-profile__presence-text"
              >{{this.presenceTitle}}</span>
              {{#if this.siteSettings.enable_user_status}}
                <span class="sidebar-user-menu-profile__dot">·</span>
                {{#if this.currentUser.status}}
                  {{dEmoji this.currentUser.status.emoji}}
                  <span
                    class="sidebar-user-menu-profile__status"
                  >{{this.currentUser.status.description}}</span>
                {{else}}
                  {{i18n (themePrefix "user_menu.no_status")}}
                {{/if}}
              {{/if}}
            </span>
          {{/if}}
        </div>
      </div>
    {{else}}
      <div class="sidebar-user-menu-profile --anonymous">
        <DButton
          @action={{routeAction "showLogin"}}
          @icon="right-to-bracket"
          @label="log_in"
          class="btn-primary sidebar-user-menu-profile__login"
        />
        {{#if this.canSignUp}}
          <DButton
            @action={{routeAction "showCreateAccount"}}
            @icon="user-plus"
            @label="sign_up"
            class="btn-default sidebar-user-menu-profile__signup"
          />
        {{/if}}
      </div>
    {{/if}}
  </template>
}
