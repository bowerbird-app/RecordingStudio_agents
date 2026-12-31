# frozen_string_literal: true

class AddPhoneToRecordingStudioUserProfiles < ActiveRecord::Migration[8.1]
  def up
    unless column_exists?(:recording_studio_user_profiles, :phone_country)
      add_column :recording_studio_user_profiles, :phone_country, :string, limit: 2
    end

    unless column_exists?(:recording_studio_user_profiles, :phone_number)
      add_column :recording_studio_user_profiles, :phone_number, :string
    end

    return if column_exists?(:recording_studio_user_profiles, :show_phone_number)

    add_column :recording_studio_user_profiles, :show_phone_number, :boolean, null: false, default: false
  end

  def down
    if column_exists?(:recording_studio_user_profiles, :show_phone_number)
      remove_column :recording_studio_user_profiles, :show_phone_number
    end

    if column_exists?(:recording_studio_user_profiles, :phone_number)
      remove_column :recording_studio_user_profiles, :phone_number
    end

    return unless column_exists?(:recording_studio_user_profiles, :phone_country)

    remove_column :recording_studio_user_profiles, :phone_country
  end
end
