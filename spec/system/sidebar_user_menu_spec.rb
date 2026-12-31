# frozen_string_literal: true

RSpec.describe "Sidebar user menu" do
  fab!(:user) { Fabricate(:user, name: "Ada Lovelace") }

  let!(:theme) { upload_theme_or_component }

  it "offers login in the sidebar instead of the header for visitors" do
    visit("/")

    expect(page).to have_css(".sidebar-user-menu-profile__login")
    expect(page).to have_no_css(".d-header .login-button")
  end

  context "when logged in" do
    before { sign_in(user) }

    it "opens the account menu and remembers it" do
      visit("/")

      expect(page).to have_css(".sidebar-user-menu-profile__name", text: "Ada Lovelace")
      expect(page).to have_no_css(".sidebar-user-menu__items")

      find(".sidebar-user-menu__toggle").click
      expect(page).to have_css(".sidebar-user-menu__items .preferences")

      page.refresh
      expect(page).to have_css(".sidebar-user-menu__items .preferences")
    end

    it "toggles presence from the avatar" do
      visit("/")

      find(".sidebar-user-menu-profile__presence.is-on").click

      expect(page).to have_css(".sidebar-user-menu-profile__presence:not(.is-on)")
      try_until_success { expect(user.user_option.reload.hide_presence).to eq(true) }
    end

    it "keeps the header user menu for notifications" do
      visit("/")

      expect(page).to have_css(".d-header .current-user .d-icon-bell")
      find(".header-dropdown-toggle.current-user").click
      expect(page).to have_css(".user-menu.revamped")
      expect(page).to have_no_css("#user-menu-button-profile")
    end
  end

  context "when the setting is off" do
    before do
      theme.update_setting(:sidebar_user_menu, false)
      theme.save!
    end

    it "keeps login in the header for visitors" do
      visit("/")

      expect(page).to have_css(".d-header .login-button")
      expect(page).to have_no_css(".sidebar-user-menu")
    end

    it "keeps the avatar and the profile tab in the header" do
      sign_in(user)
      visit("/")

      expect(page).to have_css(".d-header .current-user img.avatar")
      expect(page).to have_no_css(".sidebar-user-menu")

      find(".header-dropdown-toggle.current-user").click
      expect(page).to have_css("#user-menu-button-profile")
    end
  end
end
