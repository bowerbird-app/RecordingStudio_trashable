# frozen_string_literal: true

require_relative "../test_helper"

class PageNavCloseTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.find_by(email: "admin@admin.com") ||
            User.create!(email: "admin@admin.com", password: "Password", password_confirmation: "Password")
    Current.actor = @user
    @workspace = Workspace.find_by(name: "Page Nav Close Workspace") ||
                 Workspace.create!(name: "Page Nav Close Workspace")
    @workspace_recording = RecordingStudio.create_root_recording!(@workspace, actor: @user)
  end

  test "overview keeps back and does not render a hard-coded close button" do
    sign_in @user
    get "/recording_studio_trashable"

    assert_mounted_page_has_back_without_close
  end

  test "trash bin keeps back and does not render a hard-coded close button" do
    sign_in @user
    get "/recording_studio_trashable/recordings/#{@workspace_recording.id}/trash_bin"

    assert_mounted_page_has_back_without_close
  end

  test "retention settings keep back and do not render a hard-coded close button" do
    sign_in @user
    get "/recording_studio_trashable/recordings/#{@workspace_recording.id}/trash_settings/edit"

    assert_mounted_page_has_back_without_close
  end

  private

  def assert_mounted_page_has_back_without_close
    assert_response :success
    assert_select "nav.flat-pack-page-nav a[aria-label='Go back']"
    refute_select "nav.flat-pack-page-nav a[aria-label='Close']"
    refute_select "nav.flat-pack-page-nav [aria-label='Close']"
  end
end
