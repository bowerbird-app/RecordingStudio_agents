# frozen_string_literal: true

class AddDescriptionToRecordingStudioUserProfiles < ActiveRecord::Migration[8.1]
  def up
    return if column_exists?(:recording_studio_user_profiles, :description)

    add_column :recording_studio_user_profiles, :description, :text
  end

  def down
    return unless column_exists?(:recording_studio_user_profiles, :description)

    remove_column :recording_studio_user_profiles, :description
  end
end
