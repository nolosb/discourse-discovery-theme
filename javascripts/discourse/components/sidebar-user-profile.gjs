import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import { service } from "@ember/service";
import { settings, themePrefix } from "virtual:theme";
import routeAction from "discourse/helpers/route-action";
import { ajax } from "discourse/lib/ajax";
import { bind } from "discourse/lib/decorators";
import getURL from "discourse/lib/get-url";
import DAsyncContent from "discourse/ui-kit/d-async-content";
import DButton from "discourse/ui-kit/d-button";
import DSkeleton from "discourse/ui-kit/d-skeleton";
import DUserAvatar from "discourse/ui-kit/d-user-avatar";
import dEmoji from "discourse/ui-kit/helpers/d-emoji";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import dNumber from "discourse/ui-kit/helpers/d-number";
import { i18n } from "discourse-i18n";
import { instancesFor } from "../lib/block-instances";

const BADGE_TYPES = { 1: "gold", 2: "silver", 3: "bronze" };

const STATS = [
  { key: "topics", field: "topic_count" },
  { key: "replies", field: "post_count" },
  { key: "likes", field: "likes_received" },
];

// The profile part of the bottom group. Closed: avatar, name and the status
// line. Open: three featured badges take the summary's place and stats can
// follow. The presence dot on the avatar toggles online; the title (or trust
// level) sits next to the name. Everything links to the profile
// with a link to the rest; the title (or trust level) sits next to the name;
// the status line opens core's status modal; stats come from the summary. Anonymous visitors
// get login and signup in the same slot.
export default class SidebarUserProfile extends Component {
  @service currentUser;
  @service siteSettings;

  // the full user record, for what the current user payload lacks:
  // featured badges and badge count
  @tracked profile = null;

  constructor() {
    super(...arguments);
    if (this.user) {
      this.loadProfile();
    }
  }

  async loadProfile() {
    try {
      const result = await ajax(`/u/${this.user.username_lower}.json`);
      const badgesById = Object.fromEntries(
        (result.badges ?? []).map((badge) => [badge.id, badge])
      );
      const featured = (result.user.featured_user_badge_ids ?? [])
        .map((id) => result.user_badges?.find((ub) => ub.id === id))
        .map((ub) => ub && badgesById[ub.badge_id])
        .filter(Boolean)
        .slice(0, 3)
        .map((badge) => ({
          id: badge.id,
          name: badge.name,
          icon: badge.icon,
          imageUrl: badge.image_url,
          type: BADGE_TYPES[badge.badge_type_id] ?? "bronze",
          url: getURL(`/badges/${badge.id}/${badge.slug}`),
        }));
      this.profile = {
        badges: featured,
        badgeCount: result.user.badge_count ?? 0,
      };
    } catch {
      this.profile = { badges: [], badgeCount: 0 };
    }
  }

  get badges() {
    return this.config?.show_badges ? (this.profile?.badges ?? []) : [];
  }

  get moreBadges() {
    const count = (this.profile?.badgeCount ?? 0) - this.badges.length;
    return count > 0 ? count : 0;
  }

  get badgesUrl() {
    return getURL(`/u/${this.user.username_lower}/badges`);
  }

  get config() {
    return instancesFor(settings.user, {
      placement: "sidebar",
      category: null,
    })[0];
  }

  get user() {
    return this.currentUser;
  }

  // the name whenever there is one; the username only as the fallback
  get primaryName() {
    return this.user.name || this.user.username;
  }

  // title first; trust level as the fallback so the meta line has something
  // on every site
  get title() {
    if (!this.config?.show_title) {
      return null;
    }
    if (this.user.title) {
      return this.user.title;
    }
    // core's trust level names are lowercase ("leader"); read as a title here
    const level = this.user.trustLevel?.name;
    return level ? level.charAt(0).toUpperCase() + level.slice(1) : null;
  }

  get unreadCount() {
    return this.config?.show_notifications
      ? this.user.all_unread_notifications_count
      : 0;
  }

  get notificationsUrl() {
    return getURL(`/u/${this.user.username_lower}/notifications`);
  }

  get showStats() {
    return this.config?.show_stats;
  }

  get isPresenceHidden() {
    return this.user.get("user_option.hide_presence");
  }

  get presenceTitle() {
    return this.isPresenceHidden
      ? i18n("presence_toggle.offline")
      : i18n("presence_toggle.online");
  }

  get canSignUp() {
    return (
      this.siteSettings.allow_new_registrations &&
      !this.siteSettings.invite_only &&
      !this.siteSettings.enable_discourse_connect
    );
  }

  @bind
  async fetchStats() {
    const result = await ajax(`/u/${this.user.username_lower}/summary.json`);
    const summary = result?.user_summary;
    if (!summary) {
      return null;
    }
    return STATS.map((stat) => ({
      key: stat.key,
      value: summary[stat.field] ?? 0,
      url: getURL(`/u/${this.user.username_lower}/summary`),
    }));
  }

  @action
  togglePresence() {
    this.user.set("user_option.hide_presence", !this.isPresenceHidden);
    this.user.save(["hide_presence"]);
  }

  <template>
    {{#if this.config}}
      {{#if this.user}}
        <div class="sidebar-user-profile">
          <div class="sidebar-user-profile__row">
            <span class="sidebar-user-profile__avatar-wrap">
              <DUserAvatar
                @user={{this.user}}
                @size="large"
                @hideTitle={{true}}
                @href={{this.user.path}}
                class="sidebar-user-profile__avatar"
              />
              {{#if this.config.show_presence}}
                <button
                  type="button"
                  class="sidebar-user-profile__presence
                    {{unless this.isPresenceHidden 'is-on'}}"
                  title={{this.presenceTitle}}
                  aria-label={{this.presenceTitle}}
                  aria-pressed={{if this.isPresenceHidden "false" "true"}}
                  {{on "click" this.togglePresence}}
                ></button>
              {{/if}}
            </span>

            <div class="sidebar-user-profile__text">
              <a class="sidebar-user-profile__names" href={{this.user.path}}>
                <span
                  class="sidebar-user-profile__name"
                >{{this.primaryName}}</span>
                {{#if this.title}}
                  <span
                    class="sidebar-user-profile__title"
                  >{{this.title}}</span>
                {{/if}}
              </a>

              {{#if @expanded}}
                {{#if this.badges.length}}
                  <ul class="sidebar-user-profile__badges">
                    {{#each this.badges key="id" as |badge|}}
                      <li class="sidebar-user-profile__badge --{{badge.type}}">
                        <a href={{badge.url}} title={{badge.name}}>
                          {{#if badge.imageUrl}}
                            <img src={{badge.imageUrl}} alt={{badge.name}} />
                          {{else}}
                            {{dIcon badge.icon}}
                          {{/if}}
                        </a>
                      </li>
                    {{/each}}
                    {{#if this.moreBadges}}
                      <li class="sidebar-user-profile__badge --more">
                        <a href={{this.badgesUrl}}>+{{this.moreBadges}}</a>
                      </li>
                    {{/if}}
                  </ul>
                {{/if}}
              {{else}}
                <span
                  class="sidebar-user-profile__summary
                    {{if this.user.status 'is-set'}}"
                >
                  <span
                    class="sidebar-user-profile__presence-text"
                  >{{this.presenceTitle}}</span>
                  <span class="sidebar-user-profile__dot">·</span>
                  {{#if this.user.status}}
                    {{dEmoji this.user.status.emoji}}
                    {{this.user.status.description}}
                  {{else}}
                    {{i18n (themePrefix "user.no_status")}}
                  {{/if}}
                </span>
              {{/if}}
            </div>

            {{#if this.unreadCount}}
              <a
                class="sidebar-user-profile__notifications"
                href={{this.notificationsUrl}}
                title={{i18n
                  (themePrefix "user.unread_notifications")
                  count=(dNumber this.unreadCount)
                }}
              >
                {{dIcon "bell"}}
                {{dNumber this.unreadCount}}
              </a>
            {{/if}}
          </div>

          {{#if (and @expanded this.showStats)}}
            <DAsyncContent
              @asyncData={{this.fetchStats}}
              @retainWhileReloading={{true}}
            >
              <:loading>
                <div class="sidebar-user-profile__stats" aria-busy="true">
                  <DSkeleton @variant="text" @count={{1}} @width="100%" />
                </div>
              </:loading>
              <:content as |stats|>
                <ul class="sidebar-user-profile__stats">
                  {{#each stats key="key" as |stat|}}
                    <li class="sidebar-user-profile__stat">
                      <a
                        class="sidebar-user-profile__stat-link"
                        href={{stat.url}}
                      >
                        <span class="sidebar-user-profile__stat-value">{{dNumber
                            stat.value
                          }}</span>
                        <span class="sidebar-user-profile__stat-label">{{i18n
                            (themePrefix (concat "user.stats." stat.key))
                          }}</span>
                      </a>
                    </li>
                  {{/each}}
                </ul>
              </:content>
            </DAsyncContent>
          {{/if}}
        </div>
      {{else}}
        <div class="sidebar-user-profile --anonymous">
          <DButton
            @action={{routeAction "showLogin"}}
            @icon="right-to-bracket"
            @label={{themePrefix "user.log_in"}}
            class="btn-primary sidebar-user-profile__login"
          />
          {{#if this.canSignUp}}
            <DButton
              @action={{routeAction "showCreateAccount"}}
              @icon="user-plus"
              @label={{themePrefix "user.sign_up"}}
              class="btn-default sidebar-user-profile__signup"
            />
          {{/if}}
        </div>
      {{/if}}
    {{/if}}
  </template>
}

function concat(a, b) {
  return `${a}${b}`;
}

function and(a, b) {
  return a && b;
}
