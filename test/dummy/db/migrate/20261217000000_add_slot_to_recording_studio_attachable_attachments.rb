# frozen_string_literal: true

class AddSlotToRecordingStudioAttachableAttachments < ActiveRecord::Migration[8.1]
  def change
    add_column :recording_studio_attachable_attachments, :slot, :string
    add_index :recording_studio_attachable_attachments, :slot, name: "index_rs_attachable_attachments_on_slot"
  end
end
