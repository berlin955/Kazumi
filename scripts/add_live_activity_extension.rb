#!/usr/bin/env ruby
# frozen_string_literal: true

require 'xcodeproj'

ROOT = File.expand_path('..', __dir__)
PROJECT_PATH = File.join(ROOT, 'ios', 'Runner.xcodeproj')
APP_TARGET_NAME = 'Runner'
EXTENSION_NAME = 'KazumiLiveActivity'
DEFAULT_BUNDLE_ID = 'com.example.kazumi'

app_bundle_id = ENV.fetch('KAZUMI_BUNDLE_ID', DEFAULT_BUNDLE_ID).strip
app_bundle_id = DEFAULT_BUNDLE_ID if app_bundle_id.empty?
extension_bundle_id = "#{app_bundle_id}.KazumiLiveActivity"

project = Xcodeproj::Project.open(PROJECT_PATH)
app_target = project.targets.find { |target| target.name == APP_TARGET_NAME }
abort("Unable to find #{APP_TARGET_NAME} target") if app_target.nil?

extension_target = project.targets.find { |target| target.name == EXTENSION_NAME }
extension_target ||= project.new_target(:app_extension, EXTENSION_NAME, :ios, '16.1')

shared_group = project.main_group.find_subpath('Shared', true)
shared_group.path = 'Shared'
extension_group = project.main_group.find_subpath(EXTENSION_NAME, true)
extension_group.path = EXTENSION_NAME

shared_file = shared_group.files.find { |file| file.path == 'KazumiPlaybackAttributes.swift' }
shared_file ||= shared_group.new_file('KazumiPlaybackAttributes.swift')
widget_file = extension_group.files.find { |file| file.path == 'KazumiLiveActivity.swift' }
widget_file ||= extension_group.new_file('KazumiLiveActivity.swift')

def add_source_file(target, file_ref)
  phase = target.source_build_phase
  return if phase.files_references.any? { |existing| existing == file_ref }

  phase.add_file_reference(file_ref)
end

add_source_file(app_target, shared_file)
add_source_file(extension_target, shared_file)
add_source_file(extension_target, widget_file)

app_target.build_configurations.each do |config|
  config.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = app_bundle_id
end

extension_target.build_configurations.each do |config|
  settings = config.build_settings
  settings['CLANG_ENABLE_MODULES'] = 'YES'
  settings['CODE_SIGN_STYLE'] = 'Automatic'
  settings['CURRENT_PROJECT_VERSION'] = '1'
  settings['GENERATE_INFOPLIST_FILE'] = 'NO'
  settings['INFOPLIST_FILE'] = "#{EXTENSION_NAME}/Info.plist"
  settings['IPHONEOS_DEPLOYMENT_TARGET'] = '16.1'
  settings['LD_RUNPATH_SEARCH_PATHS'] = [
    '$(inherited)',
    '@executable_path/../../Frameworks'
  ]
  settings['MARKETING_VERSION'] = '1.0'
  settings['PRODUCT_BUNDLE_IDENTIFIER'] = extension_bundle_id
  settings['PRODUCT_BUNDLE_PACKAGE_TYPE'] = 'XPC!'
  settings['PRODUCT_NAME'] = '$(TARGET_NAME)'
  settings['SKIP_INSTALL'] = 'YES'
  settings['SWIFT_EMIT_LOC_STRINGS'] = 'YES'
  settings['SWIFT_VERSION'] = '5.0'
  settings['TARGETED_DEVICE_FAMILY'] = '1,2'
end

unless app_target.dependencies.any? { |dependency| dependency.target == extension_target }
  app_target.add_dependency(extension_target)
end

embed_phase = app_target.copy_files_build_phases.find do |phase|
  phase.symbol_dst_subfolder_spec == :plug_ins
end
if embed_phase.nil?
  embed_phase = app_target.new_copy_files_build_phase('Embed App Extensions')
  embed_phase.symbol_dst_subfolder_spec = :plug_ins
end

embed_file = embed_phase.files.find do |build_file|
  build_file.file_ref == extension_target.product_reference
end
if embed_file.nil?
  embed_file = embed_phase.add_file_reference(extension_target.product_reference)
end
embed_file.settings = { 'ATTRIBUTES' => %w[CodeSignOnCopy RemoveHeadersOnCopy] }

project.save
puts "Configured #{EXTENSION_NAME} for #{app_bundle_id}"
