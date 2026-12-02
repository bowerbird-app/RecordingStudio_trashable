# frozen_string_literal: true

module RecordingStudioTrashable
  module CopyHelper
    def trashable_t(...)
      Copy.t(...)
    end

    def trashable_copy(override, key, **)
      Copy.value(override, key, **)
    end

    def recording_studio_trashable_type_label(recordable_type)
      type_name = recordable_type.to_s
      recordable_class = type_name.safe_constantize
      return type_name.demodulize.titleize unless recordable_class.respond_to?(:model_name)

      recordable_class.model_name.human
    end

    def trashable_document_attributes(extra = {})
      attributes = { lang: I18n.locale.to_s }.merge(extra)
      attributes.merge!(recording_studio_locale_attributes) if respond_to?(:recording_studio_locale_attributes)
      return attributes unless respond_to?(:flat_pack_copy_data)

      attributes[:data] = (attributes[:data] || {}).merge(flat_pack_copy_data)
      attributes
    end
  end
end
