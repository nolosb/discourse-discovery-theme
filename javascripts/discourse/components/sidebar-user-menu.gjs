import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { action } from "@ember/object";
import { service } from "@ember/service";
import { themePrefix } from "virtual:theme";
import UserMenuProfileTabContent from "discourse/components/user-menu/profile-tab-content";
import DButton from "discourse/ui-kit/d-button";
import SidebarUserMenuProfile from "./sidebar-user-menu-profile";

const STORE_KEY = "discovery-sidebar-user-menu-expanded";

// The bottom of the sidebar, pinned above the footer. Closed, it is one row:
// avatar, name and a summary line. Open, the avatar grows, badges appear and
// core's account menu unfolds below. The chevron remembers its state per
// browser. Main panel only; chat and admin panels keep their own.
export default class SidebarUserMenu extends Component {
  @service currentUser;
  @service keyValueStore;
  @service sidebarState;

  @tracked expanded = this.keyValueStore.get(STORE_KEY) === "true";

  get label() {
    return themePrefix(this.expanded ? "user_menu.hide" : "user_menu.show");
  }

  @action
  toggle() {
    this.expanded = !this.expanded;
    this.keyValueStore.set({ key: STORE_KEY, value: String(this.expanded) });
  }

  // core's profile tab closes its dropdown before opening a modal; there is
  // no dropdown here
  @action
  closeUserMenu() {}

  <template>
    {{#if this.sidebarState.showMainPanel}}
      <div class="sidebar-user-menu {{if this.expanded '--expanded'}}">
        {{#if this.currentUser}}
          <DButton
            @action={{this.toggle}}
            @icon={{if this.expanded "chevron-down" "chevron-up"}}
            @title={{this.label}}
            @ariaLabel={{this.label}}
            aria-expanded={{if this.expanded "true" "false"}}
            data-sidebar-keep-open
            class="btn-flat sidebar-user-menu__toggle"
          />
        {{/if}}
        <SidebarUserMenuProfile @expanded={{this.expanded}} />
        {{#if this.currentUser}}
          {{#if this.expanded}}
            <UserMenuProfileTabContent
              @class="sidebar-user-menu__items"
              @closeUserMenu={{this.closeUserMenu}}
            />
          {{/if}}
        {{/if}}
      </div>
    {{/if}}
  </template>
}
