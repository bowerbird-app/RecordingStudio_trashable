# frozen_string_literal: true

require "test_helper"

class TrashBinTypeLabelTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.find_by(email: "admin@admin.com") ||
            User.create!(email: "admin@admin.com", password: "Password", password_confirmation: "Password")
    Current.actor = @user
    @workspace = Workspace.create!(name: "Type Label Workspace #{SecureRandom.hex(4)}")
    @workspace_recording = RecordingStudio.create_root_recording!(@workspace, actor: @user)
    sign_in @user
  end

  test "trash bin shows the human name for a namespaced recordable" do
    trash_press_clipping("Festival review")

    get trash_bin_path

    assert_response :success
    assert_includes response.body, "Festival review"
    assert_includes response.body, "Press clipping"
    refute_includes response.body, "Demo::PressClipping"
  end

  test "trash bin shows the translated model name when an activerecord key is set" do
    trash_press_clipping("Translated clipping")
    I18n.backend.store_translations(
      :en,
      activerecord: { models: { Demo::PressClipping.model_name.i18n_key => "Clipping" } }
    )

    get trash_bin_path

    assert_response :success
    assert_includes response.body, "Translated clipping"
    assert_includes response.body, "Clipping"
    refute_includes response.body, "Demo::PressClipping"
    refute_includes response.body, "Press clipping"
  ensure
    models = I18n.backend.send(:translations).dig(:en, :activerecord, :models)
    models&.delete(Demo::PressClipping.model_name.i18n_key.to_sym)
  end

  test "type label falls back when the class cannot be resolved" do
    label = ApplicationController.helpers.recording_studio_trashable_type_label("Missing::PressClipping")

    assert_equal "Press Clipping", label
    refute_includes label, "Missing::PressClipping"
  end

  private

  def trash_bin_path
    "/recording_studio_trashable/recordings/#{@workspace_recording.id}/trash_bin"
  end

  def trash_press_clipping(title)
    recording = @workspace_recording.record(
      Demo::PressClipping,
      actor: @user,
      parent_recording: @workspace_recording
    ) do |clipping|
      clipping.title = title
      clipping.slug = "#{title.parameterize}-#{SecureRandom.hex(4)}"
    end
    recording.recording_studio_trashable_trash!(actor: @user)
  end
end
