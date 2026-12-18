#!/usr/bin/env ruby
# frozen_string_literal: true

# Checks this site's pages against the rules in formatting_guide.md.
#
#   ruby _scripts/page_check.rb            # after a build, so _site/ exists
#
# _scripts/build_checks.rb runs this after every build (local preview and GitHub CI), so you
# normally don't need to run it yourself. It reports:
# - Hard-coded links to robotics102.org/um-...: they point at one semester's site. Use relative_url
#   (or absolute_url in commands like wget).
# - Links and images starting with "/" but without relative_url: they break on the live site,
#   which is served under /um-w27.
# - Links to pages, files, or #sections on this site that don't exist in the built site (_site/).
# - Code blocks without a language (```cpp, ```bash, or ```text for program output).
# - Classes ({: .label-red }, class="...") that no CSS in the built site defines, such as a
#   misspelled callout or icon name: they do nothing.
# - Staff files (_staff/*.md) missing a name or role, or naming a photo that isn't in
#   assets/images/staff/.
#
# These are errors: GitHub CI fails on them. Warnings, which never fail CI, are for things a page
# should have but doesn't need: a table of contents on a page with TOC_MIN_SECTIONS or more "##"
# sections, and an email, a photo, and a known role in a staff file.
#
# Links in code blocks and {% raw %} sections are skipped, except for the hard-coded link rule
# (a wget command in a code block still needs the right URL).
#
# Uses only the Ruby standard library.

require "set"
require "uri"
require "yaml"

module PageCheck
  Problem = Struct.new(:file, :line, :col, :message, :level) do
    def warning? = level == :warning

    def to_s
      "#{file}:#{line}:#{col}: #{message}"
    end
  end

  HARDCODED = %r{https?://(?:www\.)?robotics102\.org/(um-[\w-]+)[^\s)`'"<>]*}.freeze
  # Markdown links and images: [text](target). A Liquid target may contain spaces.
  MD_LINK = /\]\(\s*(\{\{.*?\}\}[^)\s]*|[^)\s]+)/.freeze
  MD_REF = /^[ \t]*\[[^\]]+\]:[ \t]*(\S+)/.freeze
  HTML_LINK = /\b(?:href|src)\s*=\s*["']([^"']+)["']/.freeze
  LIQUID_URL = /\A\{\{\s*["']([^"']*)["']\s*\|\s*(?:relative_url|absolute_url)\s*\}\}(.*)\z/.freeze
  EXTERNAL = %r{\A(?:[a-z][a-z0-9+.-]*:|//)}i.freeze
  FENCE = /^[ \t]*(`{3,}|~{3,})/.freeze
  # Kramdown attribute lists, {: .class #id key="value" }; "{::" starts other kramdown syntax.
  IAL = /\{:(?!:)([^}]*)\}/.freeze
  HTML_CLASS = /\bclass\s*=\s*(["'])(.*?)\1/.freeze
  CSS_CLASS = /\.(-?[A-Za-z_][\w-]*)/.freeze
  # Classes that kramdown itself acts on, so they need no CSS.
  KRAMDOWN_CLASSES = %w[no_toc].freeze
  TOC_MIN_SECTIONS = 3
  SECTION = /^##[ \t]+\S/.freeze
  STAFF_DIR = "_staff"
  STAFF_PHOTOS = "assets/images/staff"
  # index.md lists these roles; other roles are kept but not shown.
  SHOWN_ROLES = ["Instructor", "Graduate Student Instructor", "Instructional Aide"].freeze
  HIDDEN_ROLES = ["Support Staff", "Legacy Instructor"].freeze

  module_function

  # Returns the problems found in the site's source pages, checking targets against site_dir.
  def run(root: Dir.pwd, site_dir: File.join(root, "_site"))
    built = File.directory?(site_dir)
    @root = root
    @ids = {}
    @classes = built ? defined_classes(site_dir) : nil
    problems = source_pages(root).flat_map do |path|
      check_page(root, path, built ? site_dir : nil)
    end
    (problems + check_staff(root)).sort_by { |p| [p.file, p.line, p.col] }
  end

  # Pages Jekyll renders: Markdown and HTML files with front matter, outside _-folders and dot-folders.
  def source_pages(root)
    Dir.glob("**/*.{md,markdown,html}", base: root).reject do |rel|
      rel.split("/")[0...-1].any? { |dir| dir.start_with?("_", ".") } ||
        %w[vendor node_modules].include?(rel.split("/").first)
    end.select { |rel| File.binread(File.join(root, rel), 4) == "---\n" }.sort
  end

  def check_page(root, rel, site_dir)
    text = File.read(File.join(root, rel), encoding: "UTF-8")
    problems = []

    no_raw = mask(text, raw_ranges(text))
    no_raw.scan(HARDCODED) do
      m = Regexp.last_match
      problems << problem(rel, text, m.begin(0),
                          "Hard-coded link to the #{m[1]} site (#{m[0]}). Use " \
                          "{{ '/path' | relative_url }}, or absolute_url in commands like wget.")
    end

    fence_ranges, bare_fences = fences(text)
    bare_fences.each do |offset|
      problems << problem(rel, text, offset,
                          "Code block has no language. Add one after the ``` (cpp, python, bash, yaml), " \
                          "or text for program output.")
    end

    prose = mask(no_raw, front_matter_ranges(text) + fence_ranges)
    links(prose).each do |target, offset|
      message = check_target(rel, target, site_dir)
      problems << problem(rel, text, offset, message) if message
    end

    sections = prose.enum_for(:scan, SECTION).map { Regexp.last_match.begin(0) }
    if sections.size >= TOC_MIN_SECTIONS && !prose.include?("{:toc}")
      problems << problem(rel, text, sections.first,
                          "Page has #{sections.size} sections but no table of contents. Add one before " \
                          "the first \"##\" section (see Page Setup in formatting_guide.md).", level: :warning)
    end

    classes(prose).each do |name, offset|
      next if @classes.nil? || @classes.include?(name) || KRAMDOWN_CLASSES.include?(name)

      problems << problem(rel, text, offset,
                          "Class \"#{name}\" isn't defined in the site's CSS, so it does nothing. Check " \
                          "the spelling against formatting_guide.md, or define it in _sass/custom/custom.scss.")
    end
    problems
  end

  def check_staff(root)
    Dir.glob("#{STAFF_DIR}/*.md", base: root).sort.flat_map do |rel|
      text = File.read(File.join(root, rel), encoding: "UTF-8")
      front = text[/\A---\n(.*?)^---/m, 1]
      next [Problem.new(rel, 1, 1, "Staff file has no front matter (see formatting_guide.md).", :error)] unless front

      data = begin
        YAML.safe_load(front) || {}
      rescue Psych::Exception => e
        next [Problem.new(rel, 1, 1, "Can't read the front matter: #{e.message}", :error)]
      end
      staff_problems(root, rel, text, data)
    end
  end

  def staff_problems(root, rel, text, data)
    problems = []
    add = lambda do |key, level, message|
      line = text.lines.index { |l| l.start_with?("#{key}:") }
      problems << Problem.new(rel, line ? line + 1 : 1, 1, message, level)
    end
    value = ->(key) { data[key].to_s.strip }
    role = value["role"]

    add["name", :error, "Staff file has no name."] if value["name"].empty?
    if role.empty?
      add["role", :error, "Staff file has no role, so it isn't shown. Use one of: #{SHOWN_ROLES.join(', ')}."]
    elsif !(SHOWN_ROLES + HIDDEN_ROLES).include?(role)
      add["role", :warning, "Role \"#{role}\" isn't listed on the home page, so this person isn't shown. " \
                            "Use one of: #{SHOWN_ROLES.join(', ')} (check the capitalization)."]
    end
    add["email", :warning, "Staff file has no email."] if value["email"].empty?
    if value["photo"].empty?
      add["photo", :warning, "Staff file has no photo. Add one to #{STAFF_PHOTOS}/ and set photo: to its file name."]
    elsif !File.file?(File.join(root, STAFF_PHOTOS, value["photo"]))
      add["photo", :error, "Photo \"#{value['photo']}\" isn't in #{STAFF_PHOTOS}/ (file names are case-sensitive)."]
    end
    problems
  end

  # Every class a page sets, with its offset.
  def classes(text)
    found = []
    text.scan(IAL) do
      start = Regexp.last_match.begin(1)
      attrs = Regexp.last_match[1].gsub(/(["']).*?\1/) { |q| " " * q.size } # skip quoted values
      attrs.scan(/(?<=\A|\s)\.([A-Za-z_][\w-]*)/) { found << [$1, start + Regexp.last_match.begin(1) - 1] }
    end
    text.scan(HTML_CLASS) do
      value = Regexp.last_match[2]
      start = Regexp.last_match.begin(2)
      next if value.include?("{{") || value.include?("{%") # set by Liquid: can't check

      value.scan(/\S+/) { found << [Regexp.last_match[0], start + Regexp.last_match.begin(0)] }
    end
    found
  end

  # Every class name that appears in a selector in the built site's CSS.
  def defined_classes(site_dir)
    Dir.glob("**/*.css", base: site_dir).each_with_object(Set.new) do |rel, set|
      css = File.read(File.join(site_dir, rel), encoding: "UTF-8")
      css = css.gsub(%r{/\*.*?\*/}m, "").gsub(/url\([^)]*\)/, "").gsub(/(["']).*?\1/, "")
      css.scan(CSS_CLASS) { set << $1 }
    end
  end

  # Every link target in the text, with its offset.
  def links(text)
    [MD_LINK, MD_REF, HTML_LINK].flat_map do |pattern|
      found = []
      text.scan(pattern) { found << [Regexp.last_match[1], Regexp.last_match.begin(1)] }
      found
    end.sort_by(&:last)
  end

  # Returns a message if the target breaks one of the rules, or nil.
  def check_target(rel, target, site_dir)
    if (m = LIQUID_URL.match(target))
      path = m[1] + m[2]
      return "relative_url needs a path starting with \"/\": '#{m[1]}'." unless path.start_with?("/")

      return site_dir && missing(rel, path, site_dir)
    end
    return nil if target.include?("{{") || target.include?("{%") # other Liquid: can't check
    return nil if target.match?(EXTERNAL)

    if target.start_with?("/")
      return "\"#{target}\" starts with \"/\" but doesn't use relative_url, so it breaks on the " \
             "live site. Use {{ '#{target}' | relative_url }}."
    end

    return nil unless site_dir

    path, anchor = target.split("#", 2)
    url = path.empty? ? page_url(rel) : URI.join("http://site#{page_url(rel)}", path).path
    missing(rel, anchor ? "#{url}##{anchor}" : url, site_dir, shown: target)
  rescue URI::Error
    "Can't read the link \"#{target}\"."
  end

  # Returns a message if the URL path (with an optional #section) isn't in the built site.
  def missing(rel, url, site_dir, shown: url)
    path, anchor = url.split("#", 2)
    path = page_url(rel) if path.empty?
    file = built_file(site_dir, URI.decode_www_form_component(path.split("?").first))
    return "Link to \"#{shown}\": no such page or file in the built site." unless file
    return nil if anchor.nil? || anchor.empty? || anchor == "top" || !file.end_with?(".html")
    return nil if ids(file).include?(anchor)

    "Link to \"#{shown}\": the page has no section with id \"#{anchor}\"."
  end

  def built_file(site_dir, path)
    base = File.join(site_dir, path)
    [base, "#{base}.html", File.join(base, "index.html")].find { |f| File.file?(f) }
  end

  def ids(file)
    @ids[file] ||= File.read(file, encoding: "UTF-8").scan(/\bid=["']([^"']+)["']/).flatten.to_set
  end

  # The URL Jekyll gives a source page (pages here use the default permalinks).
  def page_url(rel)
    source = File.join(@root || Dir.pwd, rel)
    permalink = File.read(source, encoding: "UTF-8")[/\A---\n.*?^---/m].to_s[/^permalink:\s*["']?([^"'\s]+)/, 1] if File.file?(source)
    return permalink if permalink

    url = "/#{rel.sub(/\.(?:md|markdown|html)\z/, '.html')}"
    url.sub(%r{(?:\A|/)index\.html\z}) { |s| s.start_with?("/") ? "/" : "" }
  end

  def front_matter_ranges(text)
    m = /\A---\n.*?^---\s*$/m.match(text)
    m ? [m.begin(0)...m.end(0)] : []
  end

  def raw_ranges(text)
    ranges = []
    text.scan(/\{%-?\s*raw\s*-?%\}.*?\{%-?\s*endraw\s*-?%\}/m) do
      ranges << (Regexp.last_match.begin(0)...Regexp.last_match.end(0))
    end
    ranges
  end

  # Returns the ranges of fenced code blocks, and the offsets of the ones without a language.
  def fences(text)
    ranges = []
    bare = []
    open = nil
    offset = 0
    text.each_line do |line|
      if (m = FENCE.match(line))
        if open.nil?
          open = [offset, m[1]]
          bare << (offset + m.begin(1)) if line[m.end(1)..].strip.empty?
        elsif m[1][0] == open[1][0] && m[1].size >= open[1].size && line.strip == m[1]
          ranges << (open[0]...(offset + line.size))
          open = nil
        end
      end
      offset += line.size
    end
    ranges << (open[0]...text.size) if open
    [ranges, bare]
  end

  # Blanks out the ranges, keeping newlines so offsets and line numbers stay the same.
  def mask(text, ranges)
    out = text.dup
    ranges.each { |r| out[r] = text[r].gsub(/[^\n]/, " ") }
    out
  end

  def problem(rel, text, offset, message, level: :error)
    before = text[0...offset]
    Problem.new(rel, before.count("\n") + 1, offset - (before.rindex("\n") || -1), message, level)
  end
end

if $PROGRAM_NAME == __FILE__
  site_dir = ARGV.first || "_site"
  warn "No #{site_dir}/ folder: build the site first to check that links lead somewhere." \
    unless File.directory?(site_dir)
  problems = PageCheck.run(site_dir: site_dir)
  warnings, errors = problems.partition(&:warning?)
  errors.each { |p| puts "problem: #{p}" }
  warnings.each { |p| puts "warning: #{p}" }
  puts "#{errors.size} problem#{errors.size == 1 ? '' : 's'}, #{warnings.size} warning#{warnings.size == 1 ? '' : 's'}."
  exit errors.empty? ? 0 : 1
end
