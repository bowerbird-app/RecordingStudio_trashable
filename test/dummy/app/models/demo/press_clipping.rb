module Demo
  class PressClipping < ApplicationRecord
    recording_studio_recordable label: "Press clipping", plural_label: "Press clippings", root: false,
                                allowed_parent_types: %w[Workspace Project Folder]

    include RecordingStudio::Capabilities::Trashable.to
  end
end
