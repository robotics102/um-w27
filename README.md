# HelloRob UM W27

This is the course webpage for ROB 102 at the University of Michigan for Winter 2027.

This page uses the [just-the-docs](https://just-the-docs.com/) theme.

## Editing the Website

Pages are Markdown files (`index.md`, `schedule.md`, `syllabus.md`, `project_*/`, `workflows/`); site settings and the navigation links are in `_config.yml`. Starter code zips and images live in `assets/`. For how to format pages, links, and images, see the [Formatting Guide](formatting_guide.md) (on the site at `/formatting_guide.html`, not in the navigation).

### Previewing Locally

The repo includes a Docker setup, so you don't need Ruby or Jekyll installed. With [Docker](https://docs.docker.com/get-docker/) installed, run this from the repo root:

```bash
docker compose up
```

The first run takes a few minutes to install the gems. Then open <http://localhost:4002>. The site rebuilds and the browser reloads automatically when you save a file. Stop it with `Ctrl+C`.

- Changes to `_config.yml` are not picked up while the server runs: stop it and run `docker compose up` again.
- If you change the `Gemfile`, rebuild the image with `docker compose up --build`.

### Build Checks

The build runs through `_scripts/build_checks.rb`, which checks each build for problems in this site's own code and prints one summary line after it.

The just-the-docs theme still uses Sass features that are deprecated, so every build prints about 100 Sass warnings that come from the theme, not from this site. The script hides those and counts them in the summary:

```
  Warning summary: 102 from the just-the-docs theme (hidden), 0 from this site.
```

- Warnings caused by this site's own files (for example `_sass/custom/custom.scss`) and Jekyll build warnings are always shown in full.
- Pages are checked against the [Formatting Guide](formatting_guide.md) by `_scripts/page_check.rb`:
  - hard-coded `robotics102.org/um-...` links, and paths starting with `/` that don't use `relative_url`;
  - links and images to pages, files, or `#sections` that don't exist;
  - code blocks without a language;
  - classes the site's CSS doesn't define (a misspelled callout, label, or icon name does nothing);
  - staff files (`_staff/`) without a name or role, or with a photo that isn't in `assets/images/staff/`.

  Each problem is printed as `Page problem: file:line:column: what's wrong`. Things a page should have but doesn't need get a `Page warning` instead, which never fails CI: a table of contents on a page with 3 or more `##` sections, and an email, a photo, and a role the home page lists in a staff file.
- Locally none of these stop the preview. On GitHub, the CI check fails until they're fixed, with annotations pointing at the file and line.
- To see the theme's warnings too, run `docker compose run --rm -e SHOW_THEME_WARNINGS=1 --service-ports site`. On a pull request, open the CI run, choose **Re-run jobs**, and tick **Enable debug logging**.
- When a just-the-docs update lowers the theme's count, it's worth upgrading.
- If `docker compose up` prints all of the theme's warnings or can't find a file in `_scripts/`, your Docker image is older than this setup: rebuild it with `docker compose up --build`.

### Publishing Changes

1. Make your changes on a branch and preview them locally.
2. Open a pull request into `main`. The CI workflow builds the site to catch errors, warnings, and formatting problems in this site's own code (see [Build Checks](#build-checks)).
3. Once the pull request is merged into `main`, GitHub Actions builds and deploys the site to GitHub Pages automatically. It is live at <https://robotics102.org/um-w27/> within a few minutes. You can follow the deploy in the repo's **Actions** tab.
