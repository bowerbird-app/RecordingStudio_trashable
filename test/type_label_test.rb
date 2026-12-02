# frozen_string_literal: true

require "test_helper"
require "active_model"
require "active_support/core_ext/string/inflections"
require_relative "../app/helpers/recording_studio_trashable/copy_helper"

class TypeLabelTest < Minitest::Test
  module Studio
    class PressClipping
      extend ActiveModel::Naming

      def self.i18n_scope
        :activerecord
      end

      def self.lookup_ancestors
        [self]
      end
    end
  end

  def setup
    @helper = Object.new.extend(RecordingStudioTrashable::CopyHelper)
  end

  def test_namespaced_recordable_uses_the_human_model_name
    label = type_label("TypeLabelTest::Studio::PressClipping")

    assert_equal "Press clipping", label
    refute_includes label, "TypeLabelTest::Studio::PressClipping"
  end

  def test_activerecord_model_translation_replaces_the_human_name
    I18n.backend.store_translations(
      :en,
      activerecord: { models: { "type_label_test/studio/press_clipping": "Clipping" } }
    )

    assert_equal "Clipping", type_label("TypeLabelTest::Studio::PressClipping")
    refute_includes type_label("TypeLabelTest::Studio::PressClipping"), "::"
  ensure
    models = I18n.backend.send(:translations).dig(:en, :activerecord, :models)
    models&.delete(:"type_label_test/studio/press_clipping")
  end

  def test_unresolvable_class_name_is_titleized
    label = type_label("Missing::PressClipping")

    assert_equal "Press Clipping", label
    refute_includes label, "Missing::PressClipping"
  end

  def test_resolved_class_without_a_model_name_is_titleized
    label = type_label("Integer")

    assert_equal "Integer", label
  end

  private

  def type_label(recordable_type)
    @helper.recording_studio_trashable_type_label(recordable_type)
  end
end
