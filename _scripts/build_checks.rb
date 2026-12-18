#!/usr/bin/env ruby
# frozen_string_literal: true

# Runs a Jekyll command, summarizes the Sass warnings it prints, and checks pages after each build.
#
#   ruby _scripts/build_checks.rb bundle exec jekyll serve ...
#   ruby _scripts/build_checks.rb bundle exec jekyll build
#
# - Warnings from the just-the-docs theme are counted and collapsed into one summary line per build.
#   The theme still uses deprecated Sass that this site can't change (see README.md).
#   Set SHOW_THEME_WARNINGS=1 to print them in full. On GitHub Actions, re-running a job with
#   "Enable debug logging" (which sets RUNNER_DEBUG=1) does the same.
# - Warnings from this site's own files (and Jekyll build warnings) are always printed in full.
# - After each build, _scripts/page_check.rb checks the pages against formatting_guide.md
#   (links, images, code block languages).
# - Locally this never fails because of warnings or page problems: it exits with Jekyll's own exit status.
# - On GitHub Actions (GITHUB_ACTIONS=true) it fails if this site's own code caused any warning or
#   page problem, and adds annotations and a run summary. Page warnings (things a staff file should
#   have but doesn't need) are annotated but never fail it.
#
# Sass only reports every warning when `sass: verbose: true` is set in _config.yml; otherwise it
# drops repeats, which could hide a warning from this site's files.
#
# Uses only the Ruby standard library, so it runs anywhere Jekyll runs.

require "pty"
require_relative "page_check"

ANSI = /\e\[[\d;]*m/.freeze
# Dart Sass prints "DEPRECATION WARNING [import]:"; through Jekyll it reads "Deprecation Warning [import]:".
SASS_HEADER = /\A(?:deprecation warning|warning)(?: \[[\w-]+\])?:/i.freeze
SASS_OMITTED = /repetitive deprecation warnings omitted/.freeze
# A location line: "    path/to/file.scss 12:9  @import". The path is "-" for Sass compiled from a string.
SASS_LOCATION = /\A {4}(\S+\.(?:scss|sass|css)|-) (\d+):(\d+)\s/.freeze
# Theme Sass files, the theme's stylesheet templates that Jekyll renders into assets/css/, and "-":
# the theme's just-the-docs-head-nav.css, which it compiles from a string with the scssify filter.
THEME_FILE = %r{just-the-docs-\d|(?:\A|/)just-the-docs-(?:default|light|dark|head-nav)\.scss\z|\A-\z}.freeze
JEKYLL_WARNING = /\A\s*(?:Build Warning|Liquid Warning|Deprecation|Conflict):/.freeze
BUILD_DONE = /done in \d+(?:\.\d+)? seconds/.freeze

ON_GITHUB = ENV["GITHUB_ACTIONS"] == "true"
SHOW_THEME = ENV["SHOW_THEME_WARNINGS"] == "1" || ENV["RUNNER_DEBUG"] == "1"

# Tracks warnings in Jekyll's output, line by line.
class WarningFilter
  attr_reader :site_total, :jekyll_total, :theme_total, :page_total, :page_warning_total

  def initialize
    @block = nil         # lines of the Sass warning being read
    @in_locations = false
    @theme = 0           # counts for the current build
    @site = []
    @jekyll = []
    @pages = 0
    @page_warnings = 0
    @site_total = 0      # counts for the whole run
    @jekyll_total = 0
    @theme_total = 0
    @page_total = 0
    @page_warning_total = 0
  end

  def handle(raw)
    line = raw.dup.force_encoding(Encoding::UTF_8).scrub.chomp
    plain = line.gsub(ANSI, "")

    if @block
      # A warning ends with its list of file locations; the first other line after them ends it.
      if @in_locations && plain !~ SASS_LOCATION
        finish_block
        return if plain.strip.empty? # the blank line separating warnings belongs to the warning
      else
        @block << line
        @in_locations = true if plain =~ SASS_LOCATION
        return
      end
    end

    if plain =~ SASS_HEADER && plain !~ SASS_OMITTED
      @block = [line]
      @in_locations = false
      return
    end

    puts line
    if plain =~ JEKYLL_WARNING
      @jekyll << plain.strip
      annotate("error", "Jekyll warning", plain.strip)
    end
    return unless plain =~ BUILD_DONE

    check_pages
    summarize
  end

  def finish
    finish_block if @block
    summarize if @theme.positive? || @site.any? || @jekyll.any?
  end

  private

  def finish_block
    lines = @block
    @block = nil
    @in_locations = false

    title = lines.first.gsub(ANSI, "")
    location = lines.lazy.map { |l| SASS_LOCATION.match(l.gsub(ANSI, "")) }.find(&:itself)
    path = location && location[1]

    if path && path =~ THEME_FILE
      @theme += 1
      puts lines if SHOW_THEME
    else
      @site << title
      puts lines
      if path
        annotate("error", "Sass warning", title, file: relative(path), line: location[2], col: location[3])
      else
        annotate("error", "Sass warning", title)
      end
    end
  end

  # Runs after a build finishes, when _site/ is up to date.
  def check_pages
    warnings, errors = PageCheck.run.partition(&:warning?)
    errors.each do |p|
      puts "  Page problem: #{p}"
      annotate("error", "Page problem", p.message, file: p.file, line: p.line, col: p.col)
    end
    warnings.each do |p|
      puts "  Page warning: #{p}"
      annotate("warning", "Page warning", p.message, file: p.file, line: p.line, col: p.col)
    end
    @pages = errors.size
    @page_warnings = warnings.size
  end

  def summarize
    parts = ["#{@theme} from the just-the-docs theme#{SHOW_THEME ? '' : ' (hidden)'}",
             "#{@site.size} from this site"]
    parts << "#{@jekyll.size} Jekyll build warning#{@jekyll.size == 1 ? '' : 's'}" if @jekyll.any?
    parts << "#{@pages} page problem#{@pages == 1 ? '' : 's'}" if @pages.positive?
    parts << "#{@page_warnings} page warning#{@page_warnings == 1 ? '' : 's'} (not blocking)" if @page_warnings.positive?
    puts "  Warning summary: #{parts.join(', ')}."
    if (@site.any? || @jekyll.any? || @pages.positive?) && !ON_GITHUB
      puts "  The problems from this site are shown above. Builds on GitHub fail until they're fixed."
    end

    @theme_total += @theme
    @site_total += @site.size
    @jekyll_total += @jekyll.size
    @page_total += @pages
    @page_warning_total += @page_warnings
    @pages = 0
    @page_warnings = 0
    @theme = 0
    @site = []
    @jekyll = []
  end

  def relative(path)
    path.start_with?("#{Dir.pwd}/") ? path.delete_prefix("#{Dir.pwd}/") : path
  end

  # GitHub Actions turns these lines into annotations on the run and the pull request.
  def annotate(level, title, message, file: nil, line: nil, col: nil)
    return unless ON_GITHUB

    props = ["title=#{title}"]
    props.unshift("file=#{file}", "line=#{line}", "col=#{col}") if file
    puts "::#{level} #{props.join(',')}::#{message}"
  end
end

abort "usage: ruby _scripts/build_checks.rb <command> [args...]" if ARGV.empty?

$stdout.sync = true
filter = WarningFilter.new

# A pseudo-terminal makes Jekyll print its output line by line as it happens (and keep its colors).
reader, _writer, pid = PTY.spawn(*ARGV)
reader.set_encoding(Encoding::UTF_8) # Sass warnings contain box-drawing characters
# Pass Ctrl-C / docker stop on to the command's whole process group (it runs in its own session).
%w[INT TERM].each do |signal|
  trap(signal) do
    Process.kill(signal, -pid)
  rescue Errno::ESRCH
    nil
  end
end

begin
  reader.each_line { |line| filter.handle(line) }
rescue Errno::EIO
  # The command exited and closed the terminal.
end
filter.finish
_, status = Process.wait2(pid)
exit_code = status.exitstatus || 1

if ON_GITHUB
  if (summary_path = ENV["GITHUB_STEP_SUMMARY"])
    File.open(summary_path, "a") do |f|
      f.puts "### Build checks"
      f.puts "- Sass warnings from this site: #{filter.site_total}"
      f.puts "- Jekyll build warnings: #{filter.jekyll_total}"
      f.puts "- Page problems (formatting guide): #{filter.page_total}"
      f.puts "- Page warnings (not blocking): #{filter.page_warning_total}"
      f.puts "- Sass warnings from the just-the-docs theme (not blocking): #{filter.theme_total}"
    end
  end
  puts "::notice title=Theme Sass warnings::#{filter.theme_total} deprecation warnings from the " \
       "just-the-docs theme (not blocking)."
  if exit_code.zero? && [filter.site_total, filter.jekyll_total, filter.page_total].any?(&:positive?)
    puts "This site's own code caused warnings or page problems (see above). Fix them to pass this check."
    exit_code = 1
  end
end

exit exit_code
