# HelloRob UM W27

This is the course webpage for ROB 102 at the University of Michigan for Winter 2027.

This page uses the [just-the-docs](https://just-the-docs.com/) theme.

## Editing the Website

Pages are Markdown files (`index.md`, `schedule.md`, `syllabus.md`, `project_*/`, `workflows/`); site settings and the navigation links are in `_config.yml`. Starter code zips and images live in `assets/`.

### Previewing Locally

The repo includes a Docker setup, so you don't need Ruby or Jekyll installed. With [Docker](https://docs.docker.com/get-docker/) installed, run this from the repo root:

```bash
docker compose up
```

The first run takes a few minutes to install the gems. Then open <http://localhost:4002>. The site rebuilds and the browser reloads automatically when you save a file. Stop it with `Ctrl+C`.

- Changes to `_config.yml` are not picked up while the server runs: stop it and run `docker compose up` again.
- If you change the `Gemfile`, rebuild the image with `docker compose up --build`.
- Many links in the pages are absolute (`https://robotics102.org/um-w27/...`), so clicking them in the local preview takes you to the live site, not your local copy.

### Build Warnings

The just-the-docs theme still uses Sass features that are deprecated, so every build prints about 100 Sass warnings that come from the theme, not from this site. To keep the output readable, the build runs through `_scripts/sass_warnings.rb`, which hides the theme's warnings and prints one summary line after each build:

```
  Warning summary: 102 from the just-the-docs theme (hidden), 0 from this site.
```

- Warnings caused by this site's own files (for example `_sass/custom/custom.scss`) and Jekyll build warnings are always shown in full.
- Locally they never stop the preview. On GitHub, the CI check fails until they're fixed, with annotations pointing at the file and line.
- To see the theme's warnings too, run `docker compose run --rm -e SHOW_THEME_WARNINGS=1 --service-ports site`. On a pull request, open the CI run, choose **Re-run jobs**, and tick **Enable debug logging**.
- When a just-the-docs update lowers the theme's count, it's worth upgrading.
- If `docker compose up` still prints all of the theme's warnings, your Docker image is older than this setup: rebuild it with `docker compose up --build`.

### Publishing Changes

1. Make your changes on a branch and preview them locally.
2. Open a pull request into `main`. The CI workflow builds the site to catch errors and warnings from this site's own code (see [Build Warnings](#build-warnings)).
3. Once the pull request is merged into `main`, GitHub Actions builds and deploys the site to GitHub Pages automatically. It is live at <https://robotics102.org/um-w27/> within a few minutes. You can follow the deploy in the repo's **Actions** tab.
