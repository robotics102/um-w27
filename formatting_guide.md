---
layout: default
title: Formatting Guide
nav_exclude: true
---

<!-- Staff reference page for formatting this site. Not in the navigation; open /formatting_guide.html. -->

# Formatting Guide
{: .no_toc }
Reference for course staff editing this website
{: .fs-6 .fw-300 }

Each example shows the Markdown, then the result. For anything not covered here, see the [Just the Docs documentation](https://just-the-docs.com/){:target="_blank"}. For previewing and publishing, see the repository's `README.md`. Each build checks the links, code block languages, class names, and staff files, and prints any problems; on a pull request, the CI check fails until they're fixed. Warnings (like a long page without a table of contents, or a staff file without a photo) are shown but don't fail it.

## Table of contents
{: .no_toc .text-delta }

1. TOC
{:toc}

## Page Setup

Every page starts with front matter, then a title block. On pages with 3 or more `##` sections, add a table of contents before the first one; it lists `##` and `###` headings.

```markdown
---
layout: page           # "page" for project/workflow pages, "default" for top-level pages
title: Path Planning   # sidebar and browser tab title
parent: Project 3      # parent page's title, to nest under it
nav_order: 2           # position in the sidebar
---

# Path Planning
{: .no_toc }
Project 3
{: .fs-6 .fw-300 }

## Table of contents
{: .no_toc .text-delta }

1. TOC
{:toc}
```

Other front matter options: `has_children: true` on a parent page (like a project's `index.md`), `has_toc: false` to hide the list of child pages at the bottom of a parent page, and `nav_exclude: true` to hide a page from the sidebar (like this one).

## Text and Code

Pages use standard [Markdown](https://www.markdownguide.org/basic-syntax/){:target="_blank"}. Use `##` and `###` for sections; keep `#` for the page title. Give every code block a language for highlighting (`cpp`, `python`, `bash`, `yaml`), or `text` for program output:

````markdown
```cpp
std::vector<int> neighbors = findNeighbors(idx, graph);
```
````

```cpp
std::vector<int> neighbors = findNeighbors(idx, graph);
```

## Callouts

The site defines three callouts in `_config.yml`. Put the name on the line above a paragraph:

```markdown
{: .todo }
Complete `getNeighbors()` in `planning.cpp`.

{: .hint }
`idxToCell()` and `cellToIdx()` might come in handy.

{: .warning }
This page is still being revised for the Winter 2027 semester.
```

{: .todo }
Complete `getNeighbors()` in `planning.cpp`.

{: .hint }
`idxToCell()` and `cellToIdx()` might come in handy.

{: .warning }
This page is still being revised for the Winter 2027 semester.

For lists, code, or several paragraphs, use a blockquote (`>` on each line). For a custom title, add `-title` to the name and make the first line the title:

```markdown
{: .hint-title }
> Stuck on BFS?
>
> - Draw the queue on paper for a 3x3 map.
> - Step through your loop by hand.
```

{: .hint-title }
> Stuck on BFS?
>
> - Draw the queue on paper for a 3x3 map.
> - Step through your loop by hand.

To add a type, add an entry under `callouts:` in `_config.yml` (for example `note:` with `title: Note` and `color: blue`). Colors: `blue`, `green`, `purple`, `red`, `yellow`, `grey-dk`, `grey-lt`. Restart the local preview after editing `_config.yml`.

## Links and Images

Use `relative_url` for links to pages and files on this site, so they work in the local preview and on the live site without being updated each semester. Add `{:target="_blank"}` to open external links in a new tab. Add `#section-name` (lowercase, spaces as `-`) to link to a section. In commands that need a full URL, like `wget`, use `absolute_url` instead. Don't paste full `robotics102.org` links; they point at one semester's site.

{% raw %}
```markdown
[Setting Up a Repository]({{ '/workflows/setting_up_repo.html' | relative_url }})
[Cloning]({{ '/workflows/setting_up_repo.html#cloning-the-repository' | relative_url }})
[HelloRob](https://hellorob.org){:target="_blank"}

Run `wget {{ '/assets/template_code/p0_pocket_calculator_template.zip' | absolute_url }}`
```
{% endraw %}

[Setting Up a Repository]({{ '/workflows/setting_up_repo.html' | relative_url }}),
[Cloning]({{ '/workflows/setting_up_repo.html#cloning-the-repository' | relative_url }}),
[HelloRob](https://hellorob.org){:target="_blank"}

Run `wget {{ '/assets/template_code/p0_pocket_calculator_template.zip' | absolute_url }}`

Put images in `assets/images/` (a folder per project, like `p3/`). Set the size with `style` and center with `.centered`. A path like `/assets/...` without `relative_url` breaks on the live site.

{% raw %}
```markdown
![HelloRob icon]({{ '/assets/images/icon.png' | relative_url }}){:style="width:100px;" .centered}
```
{% endraw %}

![HelloRob icon]({{ '/assets/images/icon.png' | relative_url }}){:style="width:100px;" .centered}

## Tables

```markdown
| Date | Topic | Project |
|--|--|--|
| Tue, January 26 | Git, MBot API, Drive Square | Project 1 Release |
```

| Date | Topic | Project |
|--|--|--|
| Tue, January 26 | Git, MBot API, Drive Square | Project 1 Release |

The column widths in `_sass/custom/custom.scss` (10%, 35%, 35%) apply to **every** table on the site.

## Labels, Buttons, and Text Styles

```markdown
Due Friday
{: .label .label-red }

[Autograder.io](https://autograder.io/){: .btn .btn-primary }

Bold grey text
{: .fw-700 .text-grey-dk-100 }
```

Due Friday
{: .label .label-red }

[Autograder.io](https://autograder.io/){: .btn .btn-primary }

Bold grey text
{: .fw-700 .text-grey-dk-100 }

Label colors: `label-blue` (default), `label-green`, `label-purple`, `label-red`, `label-yellow`. Text sizes: `.fs-1` to `.fs-10`. Weights: `.fw-300`, `.fw-400`, `.fw-500`, `.fw-700`.

## Icons, Collapsible Sections, and Videos

Icons come from [Font Awesome 6 Free](https://fontawesome.com/search?ic=free){:target="_blank"} (solid and brand icons). `<details markdown="block">` hides content until clicked. For YouTube, paste the embed code (**Share → Embed**) inside `<div align="center">`.

```html
<i class="fa-solid fa-flask"></i> **Labs:** Tue 9:30 AM

<details markdown="block">
<summary>Show expected output</summary>

The program should print `Found path of length: 39`.

</details>
```

<i class="fa-solid fa-flask"></i> **Labs:** Tue 9:30 AM

<details markdown="block">
<summary>Show expected output</summary>

The program should print `Found path of length: 39`.

</details>

## Staff Listings

Each staff member is a file in `_staff/`, with their photo in `assets/images/staff/`:

```yaml
---
name: Jane Doe
role: Instructional Aide              # Instructor, Graduate Student Instructor, or Instructional Aide
email: janedoe@umich.edu
photo: janedoe.jpg
pronouns: she/her                     # optional
website: https://example.com          # optional, links the name
office-hours: Mon 2-4 PM, FRB 2000    # optional
---
```

Other roles aren't shown: use `Support Staff` or `Legacy Instructor` to keep a file without listing the person. The Instructional Aides section of `index.md` currently shows "TBA" instead of the list, and the Graduate Student Instructor section is commented out.
