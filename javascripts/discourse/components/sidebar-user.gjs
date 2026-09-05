import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { action } from "@ember/object";
import { service } from "@ember/service";
import { themePrefix } from "virtual:theme";
import DButton from "discourse/ui-kit/d-button";
import SidebarUserActions from "./sidebar-user-actions";
import SidebarUserProfile from "./sidebar-user-profile";

const STORE_KEY = "pulse-sidebar-user-expanded";

// The bottom of the cockpit, pinned above the sidebar footer. Closed, it is
// one row: avatar, name and a summary line. Open, the avatar grows, badges
// appear and the account menu unfolds below. The chevron remembers its
// state per browser. Main panel only; chat and admin panels keep their own.
export default class SidebarUser extends Component {
  @service currentUser;
  @service keyValueStore;
  @service sidebarState;

  @tracked expanded = this.keyValueStore.get(STORE_KEY) === "true";

  get label() {
    return this.expanded ? "user.hide_menu" : "user.show_menu";
  }

  @action
  toggle() {
    this.expanded = !this.expanded;
    this.keyValueStore.set({ key: STORE_KEY, value: String(this.expanded) });
  }

  <template>
    {{#if this.sidebarState.showMainPanel}}
      <div class="sidebar-user {{if this.expanded '--expanded'}}">
        {{#if this.currentUser}}
          <DButton
            @action={{this.toggle}}
            @icon={{if this.expanded "chevron-down" "chevron-up"}}
            @title={{themePrefix this.label}}
            @ariaLabel={{themePrefix this.label}}
            aria-expanded={{if this.expanded "true" "false"}}
            class="btn-flat sidebar-user__toggle"
          />
        {{/if}}
        <SidebarUserProfile @expanded={{this.expanded}} />
        {{#if this.expanded}}
          <SidebarUserActions />
        {{/if}}
      </div>
    {{/if}}
  </template>
}
