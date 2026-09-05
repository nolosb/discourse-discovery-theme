import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { action } from "@ember/object";
import { service } from "@ember/service";
import { themePrefix } from "virtual:theme";
import bodyClass from "discourse/helpers/body-class";
import DButton from "discourse/ui-kit/d-button";

const STORE_KEY = "discovery-sidebar-collapsed";

// Collapses the cockpit to an icon rail and back, from inside the sidebar
// instead of the header. The state is a body class the layout stylesheets
// read (sidebar-collapsed.scss), remembered per browser. Main panel and
// desktop only: chat and admin panels need their full width, and on mobile
// the sidebar is an overlay with core's own toggle.
export default class SidebarCollapseToggle extends Component {
  @service capabilities;
  @service keyValueStore;
  @service sidebarState;

  @tracked collapsed = this.keyValueStore.get(STORE_KEY) === "true";

  get show() {
    return this.capabilities.viewport.lg && this.sidebarState.showMainPanel;
  }

  get icon() {
    return this.collapsed ? "chevron-right" : "chevron-left";
  }

  get label() {
    return this.collapsed ? "sidebar.expand" : "sidebar.collapse";
  }

  @action
  toggle() {
    this.collapsed = !this.collapsed;
    this.keyValueStore.set({ key: STORE_KEY, value: String(this.collapsed) });
  }

  <template>
    {{#if this.show}}
      {{#if this.collapsed}}
        {{bodyClass "sidebar-collapsed"}}
      {{/if}}
      <div class="sidebar-collapse-toggle">
        <DButton
          @action={{this.toggle}}
          @icon={{this.icon}}
          @title={{themePrefix this.label}}
          @ariaLabel={{themePrefix this.label}}
          aria-expanded={{if this.collapsed "false" "true"}}
          class="btn-flat sidebar-collapse-toggle__button"
        />
      </div>
    {{/if}}
  </template>
}
