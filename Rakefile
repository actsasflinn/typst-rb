require "bundler/gem_tasks"
require "rb_sys/extensiontask"
require "rake/testtask"

CROSS_PLATFORMS = %w[
  aarch64-linux
  aarch64-linux-musl
  arm64-darwin
  x64-mingw-ucrt
  x86_64-darwin
  x86_64-linux
  x86_64-linux-musl
]

spec = Bundler.load_gemspec("typst.gemspec")

Gem::PackageTask.new(spec).define

# rake-compiler only warns and then skips the content-addressable gems. RUBY_TARGET
# is set in the rb-sys-dock containers.
if ENV["RUBY_TARGET"] && !Gem::PackageTask.method_defined?(:content_addressable=)
  abort "RubyGems #{Gem::VERSION} can't build content-addressable gems, source scripts/load-rubygems.sh first"
end

RbSys::ExtensionTask.new("typst", spec) do |ext|
  ext.lib_dir = "lib/typst"
  ext.source_pattern = "*.{rs,toml}"
  ext.cross_compile = true
  ext.cross_platform = CROSS_PLATFORMS
  ext.content_addressable = true
end

# RubyGems 4.1 needs Ruby 3.2 or later, so nobody could install content-addressable
# gems for older Rubies. These stay covered by the multi-ABI gems.
CROSS_PLATFORMS.product(%w[3.0 3.1]) do |platform, abi|
  next unless Rake::Task.task_defined?("native:#{platform}")

  Rake::Task["native:#{platform}"].prerequisites.delete("native:typst:#{platform}:#{abi}")
end

Rake::Task['release'].clear
desc "Create tag #{spec.version} and build"
task "release", [:remote] => ["build", "release:guard_clean", "release:source_control_push"] do
end

Rake::TestTask.new do |t|
  t.libs << "test"
  # Absolute, because test/typst_test.rb chdirs into its own directory as it
  # loads and the loader resolves what follows it against the working directory.
  t.test_files = FileList['test/*_test.rb'].map { |f| File.expand_path(f) }
  t.verbose = true
end

task 'benchmark' do |t|
  Dir.glob("benchmarks/*.rb").each do |b|
    sh "bundle exec ruby #{b}"
  end
end

task 'gem:native' do |t|
  CROSS_PLATFORMS.each do |platform|
    sh "bundle exec rb-sys-dock --platform #{platform} --build -- . scripts/load-rubygems.sh"
  end
end

task 'gem:native:push' do |t|
  sh "gem signin"
  Dir["pkg/typst-#{spec.version}-*.gem"].each do |gem|
    sh "gem push #{gem}"
  end
end
