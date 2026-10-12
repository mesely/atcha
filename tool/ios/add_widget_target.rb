#!/usr/bin/env ruby
# Adds the AtchaWidget WidgetKit extension to ios/Runner.xcodeproj and points
# Runner at the paid-account entitlements (push + App Group).
#
#   ruby tool/ios/add_widget_target.rb <TEAM_ID> [path/to/Runner.xcodeproj]
#
# Run once, after the Apple Developer account exists (see
# tool/ios/enable_paid_account.md). Idempotent: a second run changes nothing.
require 'fileutils'
require 'xcodeproj'

team = ARGV[0] or abort 'usage: add_widget_target.rb <TEAM_ID> [project]'
path = ARGV[1] || File.expand_path('../../ios/Runner.xcodeproj', __dir__)
ios_dir = File.dirname(path)
project = Xcodeproj::Project.open(path)
runner = project.targets.find { |t| t.name == 'Runner' } or abort 'no Runner target'

if project.targets.any? { |t| t.name == 'AtchaWidget' }
  puts 'AtchaWidget already present'
  exit 0
end

widget = project.new_target(:app_extension, 'AtchaWidget', :ios, '17.0')
group = project.main_group.find_subpath('AtchaWidget', true)
group.set_source_tree('<group>')
group.set_path('AtchaWidget')
swift = group.new_reference('AtchaWidget.swift')
group.new_reference('Info.plist')
group.new_reference('AtchaWidget.entitlements')
widget.add_file_references([swift])
%w[WidgetKit SwiftUI].each do |fw|
  ref = project.frameworks_group.new_reference("System/Library/Frameworks/#{fw}.framework")
  ref.source_tree = 'SDKROOT'
  widget.frameworks_build_phase.add_file_reference(ref)
end

widget.build_configurations.each do |c|
  s = c.build_settings
  s['PRODUCT_BUNDLE_IDENTIFIER'] = 'app.atcha.atcha.AtchaWidget'
  s['PRODUCT_NAME'] = '$(TARGET_NAME)'
  s['INFOPLIST_FILE'] = 'AtchaWidget/Info.plist'
  s['GENERATE_INFOPLIST_FILE'] = 'NO'
  s['CODE_SIGN_ENTITLEMENTS'] = 'AtchaWidget/AtchaWidget.entitlements'
  s['CODE_SIGN_STYLE'] = 'Automatic'
  s['DEVELOPMENT_TEAM'] = team
  s['SWIFT_VERSION'] = '5.0'
  s['TARGETED_DEVICE_FAMILY'] = '1,2'
  s['IPHONEOS_DEPLOYMENT_TARGET'] = '17.0'
  s['SKIP_INSTALL'] = 'YES'
  s['LD_RUNPATH_SEARCH_PATHS'] = ['$(inherited)', '@executable_path/Frameworks', '@executable_path/../../Frameworks']
  s['APPLICATION_EXTENSION_API_ONLY'] = 'YES'
end

runner.add_dependency(widget)
embed = runner.copy_files_build_phases.find { |p| p.name == 'Embed Foundation Extensions' } ||
        runner.new_copy_files_build_phase('Embed Foundation Extensions')
embed.dst_subfolder_spec = '13' # PlugIns
file = embed.add_file_reference(widget.product_reference)
file.settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }

# Runner: push + App Group with the paid account.
FileUtils.cp(File.expand_path('paid/Runner.entitlements', __dir__),
             File.join(ios_dir, 'Runner', 'RunnerPaid.entitlements'))
runner.build_configurations.each do |c|
  c.build_settings['CODE_SIGN_ENTITLEMENTS'] = 'Runner/RunnerPaid.entitlements'
  c.build_settings['DEVELOPMENT_TEAM'] = team
end

project.save
puts "AtchaWidget added (team #{team}); Runner uses Runner/RunnerPaid.entitlements"
