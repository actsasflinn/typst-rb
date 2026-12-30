#set document(title: [typst.rb README])
#show link: underline
#show link: set text(blue)
#show raw.where(block: true): block.with(
  fill: luma(240),
  inset: 10pt,
  radius: 4pt,
)

= typst-rb

Ruby language binding to #link("https://github.com/typst/typst")[typst], a new markup-based typesetting system that is powerful and easy to learn.

== Rubygems

=== Pre-release

A pre-release gem is available to enable Ruby 4.1 and to enable content-addressable gems. Thanks to #link("https://github.com/dwightwatson")[dwightwatson], #link("https://github.com/edouard")[edouard], and #link("https://github.com/dmke")[dmke] for their help on Ruby 4.1 and #link("https://github.com/dmke")[dmke] for his help on content-addressable gems.

Add the following to your gemfile and `bundle install`
```ruby
gem 'typst', '>= 0.15.1.11.pre2'
```

Or install:

```
gem install typst -v 0.15.1.11.pre2 --pre
```

==== Why is this a pre-release?

Support for 4.1 is forthcoming with fixes in #link("https://github.com/oxidize-rb/actions/issues/75")[oxidize-rb/actions] and #link("https://github.com/oxidize-rb/rb-sys/pull/818")[oxidize-rb/rb-sys] needed in order for native gems to compile and push to rubygems.org. In the mean time a source gem should work for those interested in Ruby 4.1 support.

==== Content-Addressable Gems

Each native gem is also published as one smaller #link("https://blog.rubygems.org/2026/11/23/content-addressable-gems.html")[content-addressable gem] per Ruby version, starting with Ruby 3.2. RubyGems and Bundler 4.1 or later pick these on their own, older versions keep installing the native gem for all Ruby versions.

=== Regular release

 Source and native gems are provided for the following platforms: `aarch64-linux` `aarch64-linux-musl` `arm64-darwin` `x64-mingw-ucrt` `x86_64-darwin` `x86_64-linux` `x86_64-linux-musl`. The gems are built from CI #link("https://github.com/actsasflinn/typst-rb/actions/workflows/gem-push.yml")[gem-push] action and can be verified against SHA256SUMS published with the #link("https://github.com/actsasflinn/typst-rb/releases")[release].

== Installation

Add the following to your gemfile and `bundle install`
```ruby
gem 'typst', '>= 0.15.1.10'
```
or install from the command line:
```bash
gem install typst
```

== Usage

```ruby
require "typst"
```

=== Hello World
This example compiles a typst string to PDF and writes to a file.
```ruby
Typst(body: "= Hello World\nThis is your first typst PDF").compile(:pdf).write("hello_world.pdf")
```
=== The basics
This example initializes a `Typst::Base` object `t` using a string. The `t` object is basically an environment for your typst input and can take a variety of options suitable for your task which you can see in subsequent examples.
```ruby
t = Typst(body: "= Hello World\nThis is your first typst PDF")
```
This step compiles the typst input held in the `t` object and returns a `Typst::Document` object `doc`. In this case we're compiling to PDF so `doc` is a `Typst::PdfDocument` object which holds the PDF bytes and is ready to write to a file, output to a buffer, etc.
```ruby
doc = t.compile(:pdf)
```
This step writes the output to a local file in your current working directory.
```ruby
doc.write("hello_world.pdf")
```
=== Different ways to setup the typst input

==== Use a local typst file named `example.typ`
```ruby
t = Typst("example.typ")
```

==== Use a typst string
```ruby
t = Typst(body: %{hello world})
```

==== Use a zipped typst file
```ruby
t = Typst(zip: "test/main.typ.zip")
```

==== Use a remote typst file
```ruby
require "open-uri"
URI.open("https://github.com/actsasflinn/typst-rb/raw/refs/heads/main/README.typ") do |u|
  Typst(body: u.read).compile(:pdf).write("remote_readme.pdf")
end
```

==== Use a remote zipped typst file
```ruby
require "open-uri"
URI.open("https://github.com/actsasflinn/typst-rb/raw/refs/heads/main/test/hello.typ.zip") do |u|
  Tempfile.create do |f|
    f.write(u.read)
    f.rewind
    Typst(zip: f).compile(:pdf).write("remote_zipped.pdf")
  end
end
```

=== Compiling

==== Compile to PDF
```ruby
doc = t.compile(:pdf)
```

==== Compile to PDF selecting the typst supported PdfStandard
```ruby
doc = t.compile(:pdf, pdf_standards: ["2.0"])
```

==== Compile to PDF without tags
Typst tags PDFs by default so that screen readers and other assistive technology can read them. The tags can make up much of a large document's size; like the CLI's `--no-pdf-tags`, `tagged: false` leaves them out. The PDF/A-1a, A-2a, A-3a and UA-1 standards require tags.
```ruby
doc = t.compile(:pdf, tagged: false)
```

==== Compile to SVG
```ruby
doc = t.compile(:svg)
```

==== Compile to PNG
```ruby
doc = t.compile(:png)
```

==== Compile to PNG and set PPI
```ruby
doc = t.compile(:png, ppi: 72)
```

==== Compile to HTML (using Typst expirmental HTML)
```ruby
doc = t.compile(:html_experimental)
```

=== Output

==== Return compiled content as an array of bytes
One array of integers per page. For large output prefer `pages` (below), which returns binary Strings: `bytes` makes a Ruby Integer of every byte.
```ruby
pdf_bytes = Typst("readme.typ").compile(:pdf).bytes
# => [[37, 80, 68, 70, 45, 49, 46, 55, 10, 37, 128 ...]]
```

==== Write compiled output to a file
Note: for multi-page documents using formats other than PDF and HTML, pages write to multiple files, e.g. `filename_0.png`, `filename_1.png`
```ruby
doc.write("filename.pdf")
```

==== Return PDF, SVG, PNG or HTML content as an array of pages
Each page is a binary (ASCII-8BIT) String; PDF and HTML output is a single page.
```ruby
Typst("readme.typ").compile(:pdf).pages
# => ["%PDF-1.7\n%\x80\x80\x80\x80\n\n1 0 obj\n<<\n  /Type /Pages\n  /Count 3\n  /Kids [160 0 R 162 ...

Typst("readme.typ").compile(:svg).pages
# => ["<svg class=\"typst-doc\" viewBox=\"0 0 595.2764999999999 841.89105\" ...

Typst("readme.typ").compile(:png).pages
# => ["\x89PNG\r\n\x1A\n\x00\x00\x00\rIHDR\x00\x00\x04\xA7\x00\x00\x06\x94\b\ ...

Typst("readme.typ").compile(:html_experimental).pages
# => ["<!DOCTYPE html>\n<html>\n  <head>\n    <meta charset=\"utf-8\">\n    <meta name=\"viewport\" ...
```

=== More advanced setups

==== Pass values into typst using sys_inputs
```ruby
sys_inputs_example = %{
#let persons = json(bytes(sys.inputs.persons))

#for person in persons [
  #person.name is #person.age years old.\\
]
}
people = [{"name" => "John", "age" => 35}, {"name" => "Xoliswa", "age" => 45}]
data = { "persons" => people.to_json }
Typst(body: sys_inputs_example, sys_inputs: data).compile(:pdf).write("sys_inputs_example.pdf")
```

==== Apply inputs to typst to product multiple PDFs
```ruby
t = Typst(body: sys_inputs_example)
people.each do |person|
  t.with_inputs({ "persons" => [person].to_json }).compile(:pdf).write("#{person['name']}.pdf")
end
```

==== A more complex example of compiling from string using other dependency typst template, svg and font resources all in memory
```ruby
main = %{
#import "template.typ": *

#show: template.with()

#lorem(50)

#image("icon.svg")
}

template = %{
#let template(body) = {
  set text(12pt, font: "Example")
  body
}
}

icon = File.read("icon.svg")
font_bytes = File.read("Example.ttf")

Typst(body: main, dependencies: { "template.typ" => template, "icon.svg" => icon }, fonts: { "Example.ttf" => font_bytes }).compile(:pdf)
```
 
==== Use a zip file with an alternatively named main typst file
```ruby
Typst(zip: "test/main.typ.zip", main_file: "hello.typ").compile(:pdf)
```

==== Use a package from the #link("https://typst.app/universe")[Typst Universe]
Your package_example.typ file...
```typst
#import "@preview/wordometer:0.1.5": word-count, total-words
#show: word-count

In this document, there are #total-words words all up.

#word-count(total => [
  The number of words in this block is #total.words
  and there are #total.characters letters.
])
```
...compiles just like anything else
```ruby
Typst("package_example.typ").compile(:pdf).write("package_example.pdf")
```

=== Compiler warnings

A compile can succeed *and* warn. The most common case is an unknown font
family: typst substitutes a different face, the document is produced, and
nothing tells you it is in the wrong typeface. Every compiled document carries
the warnings that came with it.

```ruby
doc = Typst(body: %{#set text(font: "Not Installed")\n= Hello}).compile(:pdf)
doc.warnings?
# => true
doc.warnings
# => ["warning: unknown font family: \"Not Installed\"\n  ┌─ /tmp/.../main.typ:1:0\n ..."]
```

Each entry is one formatted diagnostic, so they can be counted, filtered or
logged individually. A clean compile returns an empty array. Warnings that
accompany a compile *error* are still included in the raised message, as before.

=== Query a typst document
```ruby
Typst("readme.typ").query("heading").result
# => 
# [{"func" => "heading",
#   "level" => 1,
#   "depth" => 1,
# ...

Typst("readme.typ").query("heading", format: "json").result(raw: true)
# => "[\n  {\n    \"func\": \"heading\",\n    \"level\": 1,\n    \"depth\": ..."

Typst("readme.typ").query("heading", format: "yaml").result(raw: true)
# => "- func: heading\n  level: 1\n  depth: 1\n  offset: 0\n  numbering: ..."

# Query results as JSON string
Typst("test/test.typ").query("heading").to_s
# => "[\n  {\n    \"func\": \"heading\",\n    \"level\": 1,\n    \"depth\": 1,\n    \"offset\": 0,\n ...

# Query results as YAML string
Typst("test/test.typ").query("heading", format: "yaml").to_s
# => "- func: heading\n  level: 1\n  depth: 1\n  offset: 0\n  numbering: null\n  supplement:\n    ...
```

=== clear the compilation cache
```ruby
# Evict all entries whose age is larger than or equal to `max_age`
max_age = 10
Typst::clear_cache(max_age)
```

=== Experimental

==== Threads and concurrency

A new experimental `concurrent` flag is added to work around Ruby's global VM lock and speed things up for batch workloads.

Set the option globally
```ruby
Typst.concurrent = true
```

Or set the option per call
```ruby
Typst(body: invoice, concurrent: true)
```

Compiling releases Ruby's global VM lock, so several threads can compile at the
same time and genuinely use several cores.

```ruby
docs = invoices.map { |invoice| Thread.new { Typst(body: invoice, concurrent: true).compile(:pdf) } }.map(&:value)
```

Eight threads compiling the same document, measured on a 24-core machine:

#table(
  columns: 3,
  align: (right, right, right),
  table.header([threads], [documents/second], [cores busy]),
  [1], [9.9], [1.00],
  [8], [36.0], [7.65],
)

That is throughput across documents, not speed within one. typst parallelizes
page runs, so a document with a single page layout is one run and stays on one
core no matter how many threads it is given.

Threads share the compilation cache and the font discovery. Compiling different
sources, with different `sys_inputs`, font paths and roots, at the same time is
safe.

Three things to know:

- A compile cannot be interrupted. `Thread#kill` and `Ctrl-C` take effect once
  it returns.
- Package storage is not safe to populate concurrently. Threads that need the
  same not-yet-cached package each download their own copy and untar it
  straight into the same directory, over each other; on Windows that fails
  outright rather than clobbering. Compile once to warm the cache before
  fanning out. Reading a package already on disk from many threads is safe.
- `clear_cache` takes the cache's write lock, so calling it in a loop while other
  threads compile will starve them. Measured with four threads compiling and one
  evicting as fast as it could, the compiles took 400 times longer. Call it
  between batches of documents, not between documents.

== Contributors & Acknowledgements
typst-rb is based on #link("https://github.com/messense/typst-py")[typst-py] by #link("https://github.com/messense")[messense]\
clear_cache was contributed by #link("https://github.com/NRicciVestmark")[NRicciVestmark]\
CI improvements were contributed by #link("https://github.com/am1006")[am1006]\
Defect resolutions by #link("https://github.com/adam12")[adam12] and #link("https://github.com/walterdavis")[walterdavis]\
Design suggestions by #link("https://github.com/alec-c4")[alec-c4]\
Compiler warnings were contributed by #link("https://github.com/TheSoloHacker47")[TheSoloHacker47] \
Font optimization patches were contributed by #link("https://github.com/dmke")[dmke] \
Concurrency patches were contributed by #link("https://github.com/dmke")[dmke] \
Fix for sys_inputs in query by #link("https://github.com/vitaliiorlov")[vitaliiorlov] \
Ability to optionally disable PDF tags by #link("https://github.com/vitaliiorlov")[vitaliiorlov] \
Reducing memory of typst compiled output from rust to ruby by #link("https://github.com/vitaliiorlov")

== License

This work is released under the Apache-2.0 license. A copy of the license is provided in the #link("https://github.com/actsasflinn/typst-rb/blob/main/LICENSE")[LICENSE] file.