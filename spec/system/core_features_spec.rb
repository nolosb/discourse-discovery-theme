# frozen_string_literal: true

# Parts of the core features examples can be skipped like so:
#   it_behaves_like "having working core features", skip_examples: %i[login likes]
#
# List of keywords for skipping examples:
# login, likes, profile, topics, topics:read, topics:reply, topics:create,
# search, search:quick_search, search:full_page
#
# For more details, see https://meta.discourse.org/t/-/361381
RSpec.describe "Core features" do
  before { upload_theme_or_component }

  # The theme hides core's categories sidebar section and replaces the core
  # new-topic button with its own block, so the core examples for those two
  # journeys are replaced below by ones that use the theme's UI. Login and the
  # profile tab move to the sidebar; sidebar_user_menu_spec.rb covers them.
  # Quick search uses the header's search field instead of core's icon.
  it_behaves_like "having working core features",
                  skip_examples: %i[
                    login
                    profile
                    search:quick_search
                    topics:read
                    topics:create
                  ]

  describe "Quick search" do
    fab!(:topic, :topic_with_op)

    let(:search_page) { PageObjects::Pages::Search.new }

    before do
      SearchIndexer.enable
      SearchIndexer.index(topic, force: true)
    end

    after { SearchIndexer.disable }

    it "searches from the header field" do
      visit("/")
      expect(search_page).to have_search_field
      expect(search_page).to have_no_search_icon

      search_page.type_in_search_menu(topic.title)
      search_page.click_search_menu_link
      expect(search_page).to have_topic_title_for_first_search_result(topic.title)
    end
  end

  describe "Topics" do
    fab!(:category) { Fabricate(:category, name: "General") }
    fab!(:topics) { Fabricate.times(3, :topic_with_op, category:) }
    fab!(:topic)
    fab!(:active_user) { Fabricate(:active_user, password: "secure_password") }

    let(:composer) { PageObjects::Components::Composer.new }

    shared_examples "reading topics" do
      it "lists latest topics" do
        expect(page).to have_css(".topic-list-item", count: 4)
      end

      it "lists topics for a category" do
        within(".topic-list") { first(".badge-category__wrapper", text: "General").click }
        expect(page).to have_css(".topic-list-item", count: 3)
      end

      it "displays a specific topic" do
        click_on(topics.first.title)
        expect(page).to have_content(topics.first.title)
        expect(page).to have_content(topics.first.first_post.raw)
      end
    end

    context "with an anonymous user" do
      before { visit "/" }

      include_examples "reading topics"
    end

    context "with a logged in user" do
      before do
        sign_in(active_user)
        visit "/"
      end

      include_examples "reading topics"

      it "creates a new topic from the sidebar button" do
        find(".block-new-topic__button", visible: true).click
        composer.fill_title("This is a new topic")
        composer.fill_content("This is a long enough sentence.")
        expect(page).to have_css(".d-editor-preview p", visible: true)
        within(".save-or-cancel") { click_button("Create Topic") }
        expect(page).to have_content("This is a new topic")
        expect(page).to have_content("This is a long enough sentence.")
      end
    end
  end
end
