# frozen_string_literal: true

require "bundler/gem_tasks"

Dir.glob("lib/tasks/**/*.rake").each { |f| load f }
require "minitest/test_task"

Minitest::TestTask.create

require "rubocop/rake_task"

RuboCop::RakeTask.new

require "rb_sys/extensiontask"

desc "Compile the extension"
task build: :compile

GEMSPEC = Gem::Specification.load("lightningcss_rb.gemspec")

RbSys::ExtensionTask.new("lightningcss_rb", GEMSPEC) do |ext|
  ext.lib_dir = "lib/lightningcss_rb"
end

task default: %i[compile test rubocop]
