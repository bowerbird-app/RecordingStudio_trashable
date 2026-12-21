# frozen_string_literal: true

require "test_helper"

class UiSurfaceTest < Minitest::Test
  def test_engine_views_use_flatpack_components
    home_view = read_repo_file("../app/views/recording_studio_trashable/home/index.html.erb")
    trash_bin_view = read_repo_file("../app/views/recording_studio_trashable/trash_bins/show.html.erb")
    retention_view = read_repo_file("../app/views/recording_studio_trashable/retention_settings/edit.html.erb")

    assert_includes home_view, "content_for :title, trashable_t(\"home.title\")"
    assert_includes home_view, "flat_pack_page_nav("
    assert_includes home_view, "back_href: recording_studio_trashable_back_path"
    refute_includes home_view, "anchor_href"
    refute_includes home_view, "anchor_tooltip"
    refute_includes home_view, "recording_studio_trashable_host_root_path"
    refute_includes home_view, "recording_studio_page_nav("
    assert_includes home_view, 'trashable_t("home.title"'
    refute_includes home_view, 'trashable_t("home.close"'
    assert_includes home_view, 'trashable_t("home.capabilities.title"'
    assert_includes home_view, 'trashable_t("home.capabilities.owns_title"'
    assert_includes home_view, 'trashable_t("home.capabilities.owns_subtitle"'
    assert_includes home_view, 'trashable_t("home.capabilities.trash"'
    assert_includes home_view, 'trashable_t("home.authorization.title"'
    assert_includes home_view, 'trashable_t("home.authorization.default_title"'
    assert_includes home_view, 'trashable_t("home.authorization.default_subtitle"'
    assert_includes home_view, "RecordingStudioTrashable::Copy.action_name(action)"
    refute_includes home_view, '<dt class="font-medium"><%= action %></dt>'
    assert_includes home_view, "<code>recording_studio_trashable_trash!</code>"
    assert_includes home_view, "<code>recording_studio_trashable_restore!</code>"
    assert_includes home_view, "<code>recording_studio_trashable_purge!</code>"
    refute_includes home_view, 'title: "Overview"'
    refute_includes home_view, 'title: "Capabilities"'
    refute_includes home_view, "FlatPack::PageNav::Component"
    refute_includes home_view, 'aria-label="Breadcrumb"'
    refute_includes home_view, "Addon pages"
    assert_includes home_view, 'class="flex flex-col gap-3 leading-relaxed"'
    assert_includes home_view, "FlatPack::SectionTitle::Component"
    assert_includes home_view, 'anchor_id: "capabilities"'
    assert_includes home_view, 'anchor_id: "authorization"'
    assert_includes home_view, "FlatPack::Card::Component"
    refute_includes home_view, 'text: "Capabilities", style: :ghost, url: "#capabilities"'
    refute_includes home_view, 'text: "Authorization", style: :ghost, url: "#authorization"'
    refute_includes home_view, "text-xl font-semibold"
    assert_includes trash_bin_view, "content_for :title, trashable_t(\"trash.title\")"
    refute_includes trash_bin_view, "FlatPack::PageTitle::Component"
    assert_includes trash_bin_view, "flat_pack_page_nav("
    assert_includes trash_bin_view, "back_href: recording_studio_trashable_back_path"
    refute_includes trash_bin_view, "anchor_href"
    refute_includes trash_bin_view, "anchor_tooltip"
    refute_includes trash_bin_view, 'trashable_t("trash.close"'
    refute_includes trash_bin_view, "recording_studio_page_nav("
    refute_includes trash_bin_view, "FlatPack::PageNav::Component"
    assert_includes trash_bin_view, "recording_studio_trashable_back_path"
    assert_includes trash_bin_view, "recording_studio_trashable_back_link_params"
    assert_includes trash_bin_view, "hidden_field_tag :back_path"
    assert_includes trash_bin_view, 'trashable_t("trash.title"'
    refute_includes trash_bin_view, 'subtitle: "Recently trashed roots"'
    assert_includes trash_bin_view, "recording_studio_trashable_retention_settings_enabled?"
    assert_includes trash_bin_view, "recording_studio_trashable_page_authorized?(:settings"
    assert_includes trash_bin_view, 'trashable_t("trash.settings"'
    assert_includes trash_bin_view, "icon: :cog"
    refute_includes trash_bin_view, 'text: "Trash settings"'
    assert_includes trash_bin_view, "register_page_nav("
    assert_includes trash_bin_view, "role: :secondary"
    assert_includes trash_bin_view,
                    "edit_recording_trash_settings_path(" \
                    "@scope_recording, recording_studio_trashable_back_link_params)"
    assert_includes trash_bin_view, "form_with url: recording_trash_bin_path(@scope_recording),"
    assert_includes trash_bin_view, "FlatPack::SearchInput::Component"
    assert_includes trash_bin_view, "@search_query"
    refute_includes trash_bin_view, 'label: "Search trashed items"'
    assert_includes trash_bin_view, 'trashable_t("trash.search_placeholder"'
    assert_includes trash_bin_view, 'id: "trash-bin-search"'
    assert_includes trash_bin_view, 'controller: "recording-studio-trashable--live-search"'
    assert_includes trash_bin_view, 'recording_studio_trashable__live_search_target: "form"'
    assert_includes trash_bin_view,
                    'action: "input->recording-studio-trashable--live-search#queueSubmit ' \
                    'search->recording-studio-trashable--live-search#queueSubmit"'
    assert_includes trash_bin_view, 'turbo_frame: "trash-bin-results"'
    assert_includes trash_bin_view, "recording_studio_trashable__live_search_delay_value: 250"
    assert_includes trash_bin_view, 'data-recording-studio-trashable--live-search-target="skeleton"'
    assert_includes trash_bin_view, "hidden data-recording-studio-trashable--live-search-target=\"skeleton\""
    refute_includes trash_bin_view, "FlatPack::Card::Component"
    assert_includes trash_bin_view, "FlatPack::Grid::Component"
    assert_includes trash_bin_view, "FlatPack::Skeleton::Component"
    assert_includes trash_bin_view, 'turbo_frame_tag "trash-bin-results"'
    assert_includes trash_bin_view, "turbo:before-fetch-request->recording-studio-trashable--live-search#showLoading"
    assert_includes trash_bin_view, "turbo:frame-load->recording-studio-trashable--live-search#hideLoading"
    assert_includes trash_bin_view, "FlatPack::Table::Component"
    assert_includes trash_bin_view, "tbody_data: { pagination_content: true }"
    assert_includes trash_bin_view, "FlatPack::Pagination::Component"
    assert_includes trash_bin_view, "mode: :infinite"
    assert_includes trash_bin_view, "loading_variant: :table"
    assert_includes trash_bin_view, "hidden_field_tag :back_path, recording_studio_trashable_back_path"
    refute_includes trash_bin_view, 'FlatPack::Button::Component.new(text: "Search"'
    refute_includes trash_bin_view, 'text: "Clear"'
    assert_includes trash_bin_view, 'trashable_t("trash.empty_search"'
    assert_includes trash_bin_view, 'trashable_t("trash.empty"'
    refute_includes trash_bin_view, "No trash roots."
    assert_includes trash_bin_view, 'trashable_t("trash.columns.name"'
    assert_includes trash_bin_view, "ERB::Util.html_escape(recording_studio_trashable_recording_label(recording))"
    assert_includes trash_bin_view, "ERB::Util.html_escape(recording_studio_trashable_type_label(recording.recordable_type))"
    assert_includes trash_bin_view, 'trashable_t("trash.columns.type"'
    assert_includes trash_bin_view, 'trashable_t("trash.columns.trashed"'
    assert_includes trash_bin_view, 'trashable_t("trash.columns.action"'
    assert_includes trash_bin_view, "FlatPack::Timestamp::Component"
    assert_includes trash_bin_view, "timestamp: recording.trashed_at"
    refute_includes trash_bin_view, "button_tag("
    refute_includes trash_bin_view, "FlatPack::Popover::Component"
    assert_includes trash_bin_view, "recording_studio_trashable_action_authorized?(:restore"
    assert_includes trash_bin_view, "recording_studio_trashable_action_authorized?(:purge"
    assert_includes trash_bin_view, "restore_recording_path(recording)"
    assert_includes trash_bin_view, "purge_recording_path(recording)"
    assert_includes trash_bin_view, 'trashable_t("trash.restore"'
    assert_includes trash_bin_view, 'trashable_t("trash.purge"'
    assert_includes trash_bin_view, 'trashable_t("confirms.restore"'
    assert_includes trash_bin_view, 'trashable_t("confirms.purge"'
    assert_includes trash_bin_view, "recording_studio_trashable_confirm_form_html"
    assert_includes trash_bin_view, "style: :danger"
    refute_includes trash_bin_view, "style: :error"
    refute_includes trash_bin_view, "html: { class: \"shrink-0\" }"
    assert_includes(
      trash_bin_view,
      'content_tag(:div, safe_join(actions), class: "flex flex-wrap items-center gap-2 xl:flex-nowrap")'
    )
    assert_includes trash_bin_view, "hidden_field_tag(:back_path, recording_studio_trashable_back_path)"
    refute_includes trash_bin_view, "rounded-xl border"
    refute_includes trash_bin_view, 'redirect_target: "origin"'
    refute_includes trash_bin_view, "origin_path: request.fullpath"
    refute_includes trash_bin_view, "return_to_recording_id: @scope_recording.id"
    assert_includes retention_view, "content_for :title, trashable_t(\"retention.title\")"
    assert_includes retention_view, "content_for :subtitle, trashable_t(\"retention.subtitle\")"
    refute_includes retention_view, "FlatPack::PageTitle::Component"
    assert_includes retention_view, "flat_pack_page_nav("
    assert_includes retention_view, "back_href: recording_studio_trashable_back_path"
    refute_includes retention_view, "anchor_href"
    refute_includes retention_view, "anchor_tooltip"
    refute_includes retention_view, 'trashable_t("retention.close"'
    refute_includes retention_view, "recording_studio_page_nav("
    refute_includes retention_view, "FlatPack::PageNav::Component"
    assert_includes retention_view, "FlatPack::Select::Component"
    assert_includes retention_view, "recording_studio_trashable_back_path"
    assert_includes retention_view,
                    "recording_trash_settings_path(@scope_recording, recording_studio_trashable_back_link_params)"
    assert_includes retention_view, 'trashable_t("retention.title"'
    assert_includes retention_view, 'trashable_t("retention.subtitle"'
    assert_includes retention_view, 'trashable_t("retention.label"'
    assert_includes retention_view, "name: \"\#{form.object_name}[purge_after_days]\""
    assert_includes retention_view, 'trashable_t("retention.save"'
    refute_includes retention_view, "FlatPack::Card::Component"
    refute_includes retention_view, "form.select :purge_after_days"
    refute_includes retention_view, "rounded-lg border border["
    refute_includes retention_view, 'text: "Back to trash bin"'
  end

  def test_engine_uses_recording_studio_default_layout
    application_controller = read_repo_file("../app/controllers/recording_studio_trashable/application_controller.rb")
    dummy_application_controller = File.read(
      File.expand_path("dummy/app/controllers/application_controller.rb", __dir__)
    )
    refute File.exist?(
      File.expand_path("dummy/config/initializers/recording_studio_default_layout.rb", __dir__)
    )

    assert_includes application_controller, "recording_studio_layout { RecordingStudioTrashable.configuration.layout }"
    refute_includes application_controller, "UsesDefaultLayout"
    refute_includes application_controller, 'layout "recording_studio_trashable/application"'
    refute_includes application_controller, 'layout "recording_studio/default_layout"'
    assert_includes application_controller, "include ::Pagy::Backend"
    assert_includes application_controller, "helper ::Pagy::Frontend"
    assert_includes application_controller, "recording_studio_trashable_retention_settings_enabled?"
    assert_includes application_controller, "def recording_studio_trashable_back_path"
    assert_includes application_controller, "def recording_studio_trashable_back_link_params"
    assert_includes application_controller, "def recording_studio_trashable_confirm_form_html"
    assert_includes application_controller, "onsubmit:"
    assert_includes application_controller, "class: \"shrink-0\""
    assert_includes dummy_application_controller, "recording_studio_layout do"
    assert_includes dummy_application_controller, '"application" if devise_controller?'
    refute_includes dummy_application_controller, "UsesDefaultLayout"
    refute_includes dummy_application_controller, '"recording_studio/default_layout"'
    refute_includes dummy_application_controller, '"flat_pack_sidebar"'
    refute File.exist?(
      File.expand_path("../app/views/layouts/recording_studio_trashable/application.html.erb", __dir__)
    )
    dummy_default_layout_view = File.expand_path(
      "dummy/app/views/layouts/recording_studio/default_layout.html.erb",
      __dir__
    )
    assert File.exist?(dummy_default_layout_view)
    dummy_layout_source = File.read(dummy_default_layout_view)
    refute_includes dummy_layout_source, "dummy_language_selector"
    assert_includes dummy_layout_source, "dummy_document_attributes"
    assert_includes dummy_layout_source, "FlatPack::PageLayout::Component"
    assert_includes dummy_layout_source, "flat_pack_page_nav_tag"
    assert_includes dummy_layout_source, "page_nav_button_group"
    assert_includes dummy_layout_source, 'stylesheet_link_tag "flat_pack/application"'
    assert_operator dummy_layout_source.index('stylesheet_link_tag "flat_pack/variables"'), :<,
                    dummy_layout_source.index('stylesheet_link_tag "tailwind.css"')
    refute_includes dummy_layout_source, "floating_top_nav"
    refute_includes dummy_layout_source, "seo_image"
    refute_includes dummy_layout_source, "always_display"
    refute File.exist?(File.expand_path("dummy/app/views/layouts/flat_pack_sidebar.html.erb", __dir__))
    refute File.exist?(File.expand_path("dummy/app/views/layouts/flat_pack/_sidebar.html.erb", __dir__))
  end

  def test_retention_copy_uses_select_based_retention_period_options
    retention_view = read_repo_file("../app/views/recording_studio_trashable/retention_settings/edit.html.erb")

    assert_includes retention_view, 'trashable_t("retention.keep_until_purged"'
    assert_includes retention_view, 'trashable_t("retention.days", count: 30'
    refute_includes retention_view, "number_field :purge_after_days"
  end

  def test_controllers_stop_after_failed_mounted_page_authorization
    application_controller = read_repo_file("../app/controllers/recording_studio_trashable/application_controller.rb")
    recordings_controller = read_repo_file("../app/controllers/recording_studio_trashable/recordings_controller.rb")
    retention_controller = read_repo_file(
      "../app/controllers/recording_studio_trashable/retention_settings_controller.rb"
    )
    trash_bin_controller = read_repo_file("../app/controllers/recording_studio_trashable/trash_bins_controller.rb")

    assert_includes application_controller, "return if recording_studio_trashable_page_authorized?"
    assert_includes recordings_controller, "return if performed?"
    assert_includes retention_controller, "return if performed?"
    assert_includes retention_controller, "unless recording_studio_trashable_retention_settings_enabled?"
    assert_includes trash_bin_controller, "return if performed?"
    assert_includes trash_bin_controller, "PAGE_SIZE = 25"
    assert_includes trash_bin_controller, "@search_query = params[:q].to_s.strip"
    assert_includes trash_bin_controller, "trashed_recordings_for_query("
    assert_includes trash_bin_controller, "query: @search_query"
    assert_includes trash_bin_controller, ".reorder(trashed_at: :desc, id: :desc)"
    assert_includes trash_bin_controller, "@pagy, @trashed_recordings = pagy(trashed_recordings, limit: PAGE_SIZE)"
  end

  def test_dummy_layouts_use_rounded_theme_with_flatpack_assets
    layout = File.read(File.expand_path("dummy/app/views/layouts/application.html.erb", __dir__))
    importmap = File.read(File.expand_path("dummy/config/importmap.rb", __dir__))
    javascript = File.read(File.expand_path("dummy/app/javascript/application.js", __dir__))
    css = File.read(File.expand_path("dummy/app/assets/tailwind/application.css", __dir__))

    assert_includes layout, "dummy_document_attributes"
    refute_includes layout, "dummy_language_selector"
    assert_includes layout, "bg-(--surface-page-background-color)"
    assert_includes layout, "mx-auto flex min-h-full w-full max-w-6xl items-center justify-center p-6"
    assert_includes layout, 'stylesheet_link_tag "application.css"'
    assert_includes layout, 'stylesheet_link_tag "tailwind.css"'
    assert_includes layout, 'stylesheet_link_tag "flat_pack/variables"'
    assert_includes layout, 'stylesheet_link_tag "flat_pack/rich_text"'
    assert_includes layout, 'stylesheet_link_tag "flat_pack/application"'
    assert_operator layout.index('stylesheet_link_tag "flat_pack/variables"'), :<,
                    layout.index('stylesheet_link_tag "tailwind.css"')
    assert_includes importmap, 'pin "@hotwired/turbo-rails", to: "turbo.min.js"'
    refute_includes importmap, 'pin "flat_pack/heroicons"'
    assert_includes javascript, 'import "@hotwired/turbo-rails"'
    assert_includes css, "vendor/bundle/**/flatpack/app/components/**/*.{rb,erb}"
    assert_includes css, "vendor/bundle/**/flat_pack/app/components/**/*.{rb,erb}"
    assert_includes css, "flat_pack-*/app/components/**/*.{rb,erb}"
    assert_includes css, "RecordingStudio-*/app/views/**/*.erb"
    assert_includes css, "usr/local/lib/ruby/gems/**/bundler/gems/flatpack-*/app/components/**/*.rb"
    assert_includes css, "../builds/tailwind/gem_sources.css"
    refute_includes css, "@theme {"
    refute_includes css, "--color-fp-primary"
    rake = File.read(File.expand_path("dummy/lib/tasks/tailwind_gem_sources.rake", __dir__))
    assert_includes rake, "Gem.loaded_specs"
    assert_includes rake, '"flat_pack"'
  end

  def test_engine_registers_live_search_assets
    engine_source = read_repo_file("../lib/recording_studio_trashable/engine.rb")
    importmap_source = read_repo_file("../config/importmap.rb")
    live_search_controller = read_repo_file(
      "../app/javascript/recording_studio_trashable/controllers/live_search_controller.js"
    )

    assert_includes engine_source, 'initializer "recording_studio_trashable.importmap"'
    assert_includes engine_source, 'app.config.importmap.paths << Engine.root.join("config/importmap.rb")'
    assert_includes engine_source, 'app.config.assets.paths << Engine.root.join("app/javascript")'
    assert_includes importmap_source, 'pin_all_from RecordingStudioTrashable::Engine.root.join("app/javascript/recording_studio_trashable/controllers")'
    assert_includes live_search_controller, "export default class extends Controller"
    assert_includes live_search_controller, "this.formTarget.requestSubmit()"
    assert_includes live_search_controller, "setTimeout(() => this.submit(), this.delayValue)"
    assert_includes live_search_controller, "this.skeletonTarget.hidden = false"
    assert_includes live_search_controller, "this.skeletonTarget.hidden = true"
    assert_includes live_search_controller, 'this.frameTarget.style.visibility = "hidden"'
    assert_includes live_search_controller, 'this.frameTarget.style.visibility = ""'
    assert_includes live_search_controller, 'event.target.value.trim() === ""'
  end

  def test_dummy_home_mentions_workspace_and_project_trash_bins
    view_path = File.expand_path("dummy/app/views/home/index.html.erb", __dir__)
    controller_path = File.expand_path("dummy/app/controllers/home_controller.rb", __dir__)
    lookup_path = File.expand_path("dummy/app/models/demo_recording_lookup.rb", __dir__)
    trashable_initializer_path = File.expand_path("dummy/config/initializers/recording_studio_trashable.rb", __dir__)
    seeds_path = File.expand_path("dummy/db/seeds.rb", __dir__)
    routes_path = File.expand_path("dummy/config/routes.rb", __dir__)
    source = File.read(view_path)
    controller_source = File.read(controller_path)
    lookup_source = File.read(lookup_path)
    trashable_initializer_source = File.read(trashable_initializer_path)
    seeds_source = File.read(seeds_path)
    routes_source = File.read(routes_path)
    authorization_guard =
      "@can_purge_due = @workspace_recording.present? && RecordingStudioTrashable.authorized?("
    expired_default_retention = "expired_default_retention_recording.update!(trashed_at: 45.days.ago)"
    expired_scope_retention = "expired_scope_retention_recording.update!(trashed_at: 21.days.ago)"

    assert_includes source, "flat_pack_page_nav("
    assert_includes source, 'content_for :title, "Trash demo"'
    assert_includes source, 'content_for :subtitle, "Recording Studio Trash functionality"'
    assert_includes source, 'title: "Docs"'
    assert_includes source, "demo_doc_links"
    assert_includes source, "text: \"Trash can\""
    assert_includes source, "href: recording_studio_trashable.recording_trash_bin_path("
    assert_includes source, "href: main_app.destroy_user_session_path"
    assert_includes source, "href: link.fetch(:url)"
    refute_includes source, "url: recording_studio_trashable.recording_trash_bin_path("
    refute_includes source, "url: main_app.destroy_user_session_path"
    refute_includes source, "url: link.fetch(:url)"
    assert_includes source, "text: \"Settings\""
    assert_includes source, "icon: :cog"
    refute_includes source, "text: \"Trash settings\""
    assert_includes source, "text: \"Purge\""
    assert_includes source, "main_app.purge_due_recordings_path"
    assert_includes source, "back_path: main_app.root_path"
    assert_includes source, "FlatPack::Table::Component"
    assert_includes source, 'title: "name"'
    assert_includes source, 'title: "type"'
    assert_includes source, 'title: "trash root"'
    assert_includes source, 'title: "status"'
    assert_includes source, 'title: "action"'
    assert_includes source, "FlatPack::Badge::Component"
    assert_includes source, "style = recording.trashed_at.present? ? :warning : :success"
    assert_includes source, 'recording.trash_root? ? "yes" : "no"'
    assert_includes source, "recording_studio_trashable.trash_recording_path("
    assert_includes source, "recording_studio_trashable.restore_recording_path("
    assert_includes source, "recording_studio_trashable.purge_recording_path("
    assert_includes source, "data: { turbo: false }"
    assert_includes source, 'html: { class: "shrink-0" }'
    assert_includes(
      source,
      'content_tag(:div, safe_join(actions), class: "flex flex-wrap items-center gap-2 xl:flex-nowrap")'
    )
    assert_includes source, "hidden_field_tag(:back_path, request.fullpath)"
    refute_includes source, 'redirect_target: "origin"'
    refute_includes source, "origin_path: request.fullpath"
    refute_includes source, "return_to_recording_id: @workspace_recording.id"
    assert_includes source, "recording_studio_trashable.edit_recording_trash_settings_path("
    assert_includes source, "@workspace_recording,"
    assert_includes source, "back_path: main_app.root_path"
    assert_includes controller_source, "def purge_due"
    assert_includes controller_source, "RecordingStudioTrashable.purge_due_recordings_for_all_scopes("
    assert_includes controller_source, 'metadata: { source: "dummy_home_manual_purge" }'
    assert_includes controller_source, "action: :purge"
    assert_includes controller_source, authorization_guard
    assert_includes source, "Trash not enabled"
    assert_includes source, "FlatPack::Popover::Component"
    assert_includes source, "This recordable type has not had trash enabled."
    refute_includes source, "bg-red-50"
    assert_includes controller_source, "DemoRecordingLookup.recent_projects(@workspace_recording, limit: 2)"
    assert_includes controller_source, "DemoRecordingLookup.recent_active_pages(@workspace_recording, limit: 2)"
    assert_includes controller_source, "DemoRecordingLookup.recent_trash_roots(@workspace_recording, limit: 2)"
    assert_includes lookup_source, "DEFAULT_HOME_TABLE_LIMIT = 2"
    assert_includes lookup_source, '.where(recordable_type: "Project")'
    assert_includes lookup_source, '.where(recordable_type: "Page")'
    assert_includes lookup_source, ".kept"
    refute_includes lookup_source, ".not_trashed"
    refute_includes lookup_source, "with_trashed"
    assert_includes lookup_source, ".recording_studio_trashable_trash_roots"
    assert_includes trashable_initializer_source,
                    'config.retention_purge_actor_resolver = -> { User.find_by!(email: "system@example.com") }'
    refute_includes trashable_initializer_source, "RecordingStudio.configuration.hooks.extend_model(:recording) do"
    refute_includes trashable_initializer_source, "Rails.application.config.to_prepare do"
    refute_includes trashable_initializer_source, "default_scope { where(trashed_at: nil) }"
    engine_source = File.read(File.expand_path("../lib/recording_studio_trashable/engine.rb", __dir__))
    assert_includes engine_source, 'initializer "recording_studio_trashable.recording_filter"'
    assert_includes engine_source, "RecordingStudioTrashable::RecordingFilter.register!"
    refute_includes engine_source, "recording_filter.to_prepare"
    assert_includes routes_source, 'post "purge_due", to: "home#purge_due", as: :purge_due_recordings'
    assert_includes seeds_source, "slug: \"session-archive\""
    assert_includes seeds_source, "slug: \"release-checklist\""
    assert_includes seeds_source, "slug: \"expired-default-retention\""
    assert_includes seeds_source, "slug: \"expired-scope-retention\""
    assert_includes seeds_source, "slug: \"fresh-retention\""
    assert_includes seeds_source, expired_default_retention
    assert_includes seeds_source, expired_scope_retention
    assert_includes seeds_source, "fresh_retention_recording.update!(trashed_at: 5.days.ago)"
  end

  def test_dummy_layout_renders_flash_messages_with_flat_pack_alerts
    layout_path = File.expand_path("dummy/app/views/layouts/application.html.erb", __dir__)
    source = File.read(layout_path)

    assert_includes source, "flash.each do |type, message|"
    assert_includes source, "type.to_sym == :notice ? :success : :danger"
    assert_includes source, "FlatPack::Alert::Component"
    refute_includes source, "FlatPack::SidebarLayout::Component"
  end

  def test_dummy_uses_resolver_authorization_for_signed_in_demo_users
    controller_source = File.read(File.expand_path("dummy/app/controllers/application_controller.rb", __dir__))
    initializer_source = File.read(File.expand_path("dummy/config/initializers/recording_studio_trashable.rb", __dir__))

    assert_includes controller_source, "before_action :set_current_actor"
    refute_includes controller_source, "RecordingStudio::Access"
    assert_includes initializer_source, "config.authorization_resolver"
    assert_includes initializer_source, "action.present? && actor.present?"
  end

  def test_devise_sign_in_view_uses_constrained_flatpack_card
    source = File.read(File.expand_path("dummy/app/views/devise/sessions/new.html.erb", __dir__))

    assert_includes source, "FlatPack::Grid::Component.new("
    assert_includes source, 'class: "mx-auto w-full max-w-md px-4 py-12"'
    assert_includes source, "FlatPack::Card::Component.new(background: :default, shadow: :md)"
    refute_includes source, "style: :elevated"
    assert_includes source, 'title: "Sign In"'
    assert_includes source, 'class: "mb-6"'
    assert_includes source, 'html: { class: "space-y-4" }'
    refute_includes source, "<% card.header do %>"
    refute_includes source, 'class="fixed inset-0 p-4"'
  end

  def test_dummy_events_page_is_owned_by_dummy_app
    routes_source = File.read(File.expand_path("dummy/config/routes.rb", __dir__))
    controller_source = File.read(File.expand_path("dummy/app/controllers/events_controller.rb", __dir__))
    view_source = File.read(File.expand_path("dummy/app/views/events/show.html.erb", __dir__))
    home_source = File.read(File.expand_path("dummy/app/views/home/index.html.erb", __dir__))
    application_controller = File.read(File.expand_path("dummy/app/controllers/application_controller.rb", __dir__))

    assert_includes routes_source, 'get "events", to: "events#show", as: :events'
    assert_includes controller_source, "class EventsController < ApplicationController"
    assert_includes(
      controller_source,
      "RecordingStudio::Event.includes(:recording, :recordable, " \
      ":previous_recordable, :actor, :impersonator).recent"
    )
    assert_includes controller_source, "helper_method :event_recording_label, :event_actor_label, :event_metadata"
    assert_includes controller_source, "\"\#{event.recordable_type} #\#{event.recordable_id.to_s.first(8)}\""
    assert_includes view_source, 'content_for :title, "Events"'
    assert_includes view_source, 'content_for :subtitle, "All Recording Studio events in the dummy app"'
    assert_includes view_source, "main_app.root_path"
    assert_includes view_source, "FlatPack::Table::Component"
    assert_includes view_source, "FlatPack::Popover::Component"
    assert_includes view_source, "event_recording_label(event)"
    assert_includes view_source, "event_actor_label(event)"
    assert_includes view_source, "event_metadata(event)"
    assert_includes view_source, "No events recorded yet."
    assert_includes view_source, "flat_pack_page_nav("
    assert_includes view_source, "back_href: main_app.root_path"
    refute_includes view_source, "FlatPack::PageTitle::Component"
    refute_includes view_source, "rounded-xl border"
    refute_includes view_source, 'aria-label="Breadcrumb"'
    assert_includes home_source, "demo_doc_links"
    assert_includes application_controller, 'text: "Events"'
    assert_includes application_controller, "main_app.events_path"
    refute_includes application_controller, "recording_studio_trashable.recording_events_path"
  end

  def test_recordings_controller_redirects_back_by_default_and_supports_async_responses
    source = read_repo_file("../app/controllers/recording_studio_trashable/recordings_controller.rb")
    application_controller_source = read_repo_file(
      "../app/controllers/recording_studio_trashable/application_controller.rb"
    )

    assert_includes source, "respond_with_lifecycle_success(resolved_success_message)"
    assert_includes source, "respond_with_lifecycle_error(error.message)"
    assert_includes source, "return render json: { ok: true, notice: message } if async_response?"
    assert_includes(
      source,
      "return render json: { ok: false, alert: message }, status: :unprocessable_entity if async_response?"
    )
    assert_includes(
      source,
      'request.format.json? || boolean_param(params[:async]) || params[:redirect_target].to_s == "async"'
    )
    assert_includes source, "redirect_to sync_redirect_path"
    assert_includes source, "recording_studio_trashable_back_path(fallback: fallback_redirect_path)"
    assert_includes(
      source,
      "params[:return_to_recording_id].presence || params[:recording_id].presence || fallback_scope_id"
    )
    assert_includes source, "@recording.root_recording_id.presence || @recording.id"
    assert_includes application_controller_source, "url_from(params[:back_path].presence)"
    assert_includes application_controller_source, "url_from(request.referer)"
    assert_includes application_controller_source, "|| fallback"
    refute_includes source, 'return unless params[:redirect_target].to_s == "origin"'
    refute_includes source, "url_from(params[:origin_path].presence)"
  end

  def test_showcase_controller_lists_required_pages
    controller_path = File.expand_path("dummy/app/controllers/showcase_controller.rb", __dir__)
    showcase_view_path = File.expand_path("dummy/app/views/showcase/show.html.erb", __dir__)
    source = File.read(controller_path)
    showcase_view = File.read(showcase_view_path)
    trash_root_migration =
      "add_column :recording_studio_recordings, :trash_root, :boolean, default: false, null: false"

    assert_includes source, '"setup"'
    assert_includes(
      source,
      "subtitle: \"Install the addon, run the generators, migrate the schema, and wire up retention purging.\""
    )
    assert_includes source, 'title: "Install the gem"'
    assert_includes source, 'anchor_id: "install-the-gem"'
    assert_includes source, 'code_title: "Gemfile and optional manual mount"'
    assert_includes source, 'gem "recording_studio_trashable"'
    assert_includes source, 'mount RecordingStudioTrashable::Engine, at: "/recording_studio_trashable"'
    assert_includes source, 'title: "Run the generators"'
    assert_includes source, 'anchor_id: "run-the-generators"'
    assert_includes source, "bin/rails generate recording_studio_trashable:install"
    assert_includes source, "bin/rails generate recording_studio_trashable:migrations"
    assert_includes source, 'title: "Apply the database changes"'
    assert_includes source, 'anchor_id: "apply-the-database-changes"'
    assert_includes source, "add_column :recording_studio_recordings, :trashed_at, :datetime"
    assert_includes source, trash_root_migration
    assert_includes source, "create_table :recording_studio_trashable_retention_settings, id: :uuid do |t|"
    assert_includes source, 'title: "Schedule background purges"'
    assert_includes source, 'anchor_id: "schedule-background-purges"'
    assert_includes source, 'config.retention_purge_actor_resolver = -> { User.find_by!(email: "system@example.com") }'
    assert_includes source, "RecordingStudioTrashable::RetentionPurgeJob.perform_later"
    assert_includes source, '"configuration"'
    assert_includes source, '"adding-to-a-recordable"'
    assert_includes source, '"trash-cans"'
    assert_includes source, '"trash-roots"'
    assert_includes source, '"retention"'
    assert_includes source, '"responses"'
    assert_includes source, '"methods"'
    assert_includes source, 'title: "Trash cans"'
    assert_includes source, 'subtitle: "Trash-bin pages are scoped by the parent recording you pass in."'
    assert_includes source, 'body: "A trash can shows the trash roots beneath a specific recording.'
    assert_includes source, "recording_studio_trashable.recording_trash_bin_path(@project_recording)"
    assert_includes source, "recording_studio_trashable.recording_trash_bin_path(@root_recording)"
    assert_includes source, 'title: "Trash roots"'
    assert_includes source, 'subtitle: "Explicit restore points keep nested trash operations from undoing each other."'
    assert_includes source, 'title: "How trash roots work"'
    assert_includes source, 'anchor_id: "how-trash-roots-work"'
    assert_includes source, "that recording becomes the trash_root for its subtree"
    assert_includes source, "restore a parent subtree, the walk stops before a nested recording"
    assert_includes source, 'title: "Example recording tree"'
    assert_includes source, 'code_title: "Dot list with trash roots marked"'
    assert_includes source, ". Folder Archive (trash root)"
    assert_includes source, ". Page Release Checklist (trash root)"
    assert_includes source, 'title: "Why the boundary matters"'
    assert_includes source, "remains in the trash until restored directly"
    assert_includes source, 'title: "Retention"'
    assert_includes(
      source,
      'subtitle: "How the default retention window, optional user overrides, ' \
      'and purge sweep fit together."'
    )
    assert_includes source, 'title: "App-level retention"'
    assert_includes source, 'anchor_id: "app-level-retention"'
    assert_includes source, "config.default_purge_after_days = 30"
    assert_includes source, 'title: "Recordable level retention"'
    assert_includes source, 'anchor_id: "recordable-level-retention"'
    assert_includes source, 'subtitle: "Set different retention periods for different recordables"'
    assert_includes source, "include RecordingStudio::Capabilities::Trashable.to(purge_after_days: 14)"
    assert_includes source, 'title: "Allow users to set retention periods"'
    assert_includes source, "config.allow_user_retention_settings = true"
    assert_includes source, "settings: :admin"
    assert_includes source, 'title: "How the purge background task works"'
    assert_includes source, "RecordingStudioTrashable::RetentionPurgeJob"
    assert_includes source, "bundle exec rake recording_studio_trashable:purge_due"
    assert_includes source, "SCOPE_RECORDING_IDS=123,456"
    assert_includes source, 'title: "Responses"'
    assert_includes(
      source,
      'subtitle: "Lifecycle actions redirect back by default and only switch to JSON when async is requested."'
    )
    assert_includes source, 'title: "Reload existing page"'
    assert_includes source, 'subtitle: "Default behaviour"'
    assert_includes(
      source,
      'body: "After a recording is trashed, restored or purged the current page is refreshed ' \
      'and a flash message is returned."'
    )
    assert_includes source, 'title: "Async"'
    assert_includes source, 'subtitle: "Opt-in JSON responses"'
    assert_includes(
      source,
      'body: "Use async when the page should stay in place and handle the lifecycle result in ' \
      "JavaScript. Async requests skip the redirect and return a JSON payload with either a " \
      'notice or an alert."'
    )
    refute_includes source, "hidden_field_tag :back_path, request.fullpath"
    refute_includes source, "return_to_recording_id: @workspace_recording.id"
    assert_includes source, 'code_title: "Return to the current page after trashing"'
    assert_includes source, "include RecordingStudio::Capabilities::Trashable.to"
    assert_includes source, "recording_studio_trashable_purge!("
    assert_includes source, "recording_studio_trashable_filter(:active | :trashed | :all)"
    assert_includes source, "methods: ["
    assert_includes source, 'title: "Trash a recording"'
    assert_includes source, 'title: "Filter recordings by trash state"'
    assert_includes source, 'title: "Read kept recordings"'
    assert_includes source, 'anchor_id: "read-kept-recordings"'
    assert_includes source, "RecordingStudio::Recording.kept"
    assert_includes source, 'RecordingStudio.kept_sql("child")'
    refute_includes source, "default_scope { where(trashed_at: nil) }"
    assert_includes source, 'anchor_id: "filter-recordings-by-trash-state"'
    assert_includes(
      source,
      "# Switch between active, trashed, or all recordings without changing the rest of the query."
    )
    assert_includes source, "project.recordings.recording_studio_trashable_filter(:trashed)"
    assert_includes source, 'anchor_id: "trash-a-recording"'
    assert_includes source, "# Soft delete the recording, cascade to descendants, and record who performed the action."
    assert_includes source, "# Drop a kept filter so both kept and trashed rows are returned."
    assert_includes source, "project.recordings.kept"
    assert_includes source, "project.recordings.recording_studio_trashable_filter(:all)"
    refute_includes source, "recording_studio_trashable_active"
    assert_includes source, "recording_studio_trashable_trash_roots"
    assert_includes source, "recording_studio_trashable_trash_bin"
    assert_includes source, 'metadata: { source: "bulk-cleanup" }'
    assert_includes source, "RecordingStudioTrashable.configure do |config|"
    assert_includes source, "# Enables Accessible permission checks so trash actions respect the host app's role rules."
    assert_includes source, "config.allow_unconfigured_authorization = false"
    assert_includes source, "config.authorization_roles = {"
    assert_includes source, "settings: :admin"
    assert_includes source, "trash_bin: :edit"
    refute_includes source, "manage_retention: :admin"
    assert_includes source, "config.current_actor_resolver = ->(controller:) { controller.current_user }"
    assert_includes source, "config.current_impersonator_resolver = ->(controller:) { controller.true_user }"
    assert_includes showcase_view, "flat_pack_page_nav("
    assert_includes showcase_view, "back_href: main_app.root_path"
    assert_includes showcase_view, "content_for :title, @page.fetch(:title)"
    refute_includes showcase_view, "variant: :h1"
    assert_includes showcase_view, 'class="flex flex-col gap-10"'
    assert_includes showcase_view, 'class="flex flex-col gap-6"'
    refute_includes showcase_view, 'aria-label="Breadcrumb"'
    assert_includes showcase_view, "FlatPack::CodeBlock::Component"
    assert_includes showcase_view, "@page[:sections].present?"
    assert_includes showcase_view, "@page.fetch(:sections).each do |section|"
    assert_includes showcase_view, "title: section.fetch(:title)"
    assert_includes showcase_view, "subtitle: section[:subtitle]"
    assert_includes showcase_view, "anchor_id: section[:anchor_id]"
    assert_includes showcase_view, "simple_format(section.fetch(:body))"
    assert_includes showcase_view, "code: section.fetch(:code)"
    assert_includes showcase_view, "language: section[:code_language] || :ruby"
    assert_includes showcase_view, "@page[:methods].present?"
    assert_includes showcase_view, "FlatPack::SectionTitle::Component.new("
    assert_includes showcase_view, "title: method.fetch(:title)"
    assert_includes showcase_view, "subtitle: method.fetch(:name)"
    assert_includes showcase_view, "anchor_link: true"
    assert_includes showcase_view, "anchor_id: method[:anchor_id]"
    assert_includes showcase_view, "code: method.fetch(:code)"
    assert_includes showcase_view, "language: method[:code_language] || :ruby"
    assert_includes showcase_view, 'title: method[:code_title] || "Usage"'
    assert_includes showcase_view, "@page.fetch(:table_rows)"
    assert_includes showcase_view, "@page.fetch(:wrap_table_in_card, true)"
    assert_includes showcase_view, "tag.code(row.fetch(:name))"
    assert_includes showcase_view, "tag.div(row.fetch(:description))"
    assert_includes showcase_view, "FlatPack::Table::Component.new(data: rows)"
    assert_includes showcase_view, '@page[:subtitle] || "Allow a recordable type to be trashed"'
    assert_includes showcase_view, "@page[:code_language] || :ruby"
    assert_includes showcase_view, '@page[:code_title] || "Code Example"'
    assert_includes showcase_view, "separated: true"
    refute_includes showcase_view, "separated: false"
  end

  def test_adding_to_a_recordable_owns_the_recordable_example_code
    controller_path = File.expand_path("dummy/app/controllers/showcase_controller.rb", __dir__)
    source = File.read(controller_path)

    setup_section = source[/"setup"\s*=>\s*\{.*?\n\s*\},\n/m]
    adding_section = source[/"adding-to-a-recordable"\s*=>\s*\{.*?\n\s*\},\n/m]

    refute_nil setup_section
    refute_nil adding_section
    refute_includes setup_section, 'code_title: "Adding trashable to a recordable type"'
    refute_includes setup_section, "include RecordingStudio::Capabilities::Trashable.to"
    assert_includes adding_section, 'code_title: "Adding trashable to a recordable type"'
    assert_includes adding_section, "include RecordingStudio::Capabilities::Trashable.to"
    refute_includes(
      adding_section,
      'body: "Only models that include RecordingStudio::Capabilities::Trashable.to ' \
      'receive the namespaced trash lifecycle on RecordingStudio::Recording."'
    )
  end

  def test_dummy_home_links_to_docs_pages_without_sidebar_chrome
    home_source = File.read(File.expand_path("dummy/app/views/home/index.html.erb", __dir__))
    application_controller = File.read(File.expand_path("dummy/app/controllers/application_controller.rb", __dir__))

    assert_includes home_source, "flat_pack_page_nav("
    assert_includes home_source, 'title: "Docs"'
    assert_includes home_source, "demo_doc_links"
    assert_includes application_controller, 'text: "Overview"'
    assert_includes application_controller, 'showcase_path("overview")'
    assert_includes application_controller, 'text: "Events"'
    assert_includes application_controller, "main_app.events_path"
    assert_includes application_controller, 'text: "Retention"'
    assert_includes application_controller, 'showcase_path("retention")'
    assert_includes application_controller, 'text: "Responses"'
    assert_includes application_controller, 'showcase_path("responses")'
    assert_includes application_controller, 'text: "Trash cans"'
    assert_includes application_controller, 'showcase_path("trash-cans")'
    assert_includes application_controller, 'text: "Trash roots"'
    assert_includes application_controller, 'showcase_path("trash-roots")'
    refute_includes application_controller, "FlatPack::SidebarLayout::Component"
    refute File.exist?(File.expand_path("dummy/app/views/layouts/flat_pack/_sidebar.html.erb", __dir__))
  end

  def test_overview_page_explains_trash_setup_and_boundaries
    controller_path = File.expand_path("dummy/app/controllers/showcase_controller.rb", __dir__)
    source = File.read(controller_path)

    overview_section = source[/"overview"\s*=>\s*\{.*?\n\s*\]\n\s*\},\n/m]

    refute_nil overview_section
    assert_includes overview_section, 'title: "Overview"'
    assert_includes overview_section, 'title: "Recording Studio specific trash"'
    assert_includes overview_section, 'title: "Timestamp based trash state"'
    assert_includes overview_section, 'title: "Trash and restore behavior"'
    assert_includes overview_section, 'title: "Subtree lifecycle"'
    assert_includes overview_section, 'title: "What is not trashed"'
    assert_includes overview_section, "recording_studio_recordings"
    assert_includes overview_section, "sets trashed_at to the current time"
    assert_includes overview_section, "clears trashed_at back to nil"
    assert_includes overview_section, "trash_root marks which trashed recordings appear in the trash bin"
    assert_includes overview_section, "operate on the targeted recording subtree"
    assert_includes overview_section, "does not soft-delete the underlying recordable data row"
    assert_includes overview_section, "does not trash Recording Studio event rows"
  end

  def test_readme_and_notes_document_kept_recordings
    readme = read_repo_file("../README.md")
    notes = read_repo_file("../docs/recording_studio_trashable.md")

    assert_includes readme, "without forcing a global default scope on host apps"
    assert_includes readme, "Do not register it from `to_prepare`"
    assert_includes readme, "There is no `default_scope`."
    assert_includes readme, "RecordingStudio::Recording.kept"
    assert_includes readme, "RecordingStudio.kept_sql"
    assert_includes readme, "### Sibling gem `trashed_at` mapping"
    assert_includes readme, "RecordingStudioTrashable.void_recording!"
    assert_includes readme, "update_columns"
    assert_includes readme, 'spec.add_dependency "recording_studio_trashable", "~> 1.0"'
    assert_includes readme, 'require "recording_studio_trashable/query"'
    assert_includes readme, "### Sibling gem query-only opt-out"
    refute_includes readme, "recording_studio_trashable_active"
    refute_includes readme, "recording_studio_trashable_kept_sql"
    assert_includes notes, "## Kept recordings"
    assert_includes notes, "register_recording_filter(:trashable"
    assert_includes notes, "Do not register the filter from `to_prepare`"
    assert_includes notes, "RecordingStudioTrashable.void_recording!"
    assert_includes notes, "update_columns"
    refute_includes notes, "default_scope { where(trashed_at: nil) }"
  end

  private

  def read_repo_file(path)
    File.read(File.expand_path(path, __dir__))
  end
end
