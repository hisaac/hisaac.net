# AGENTS.md

This file provides guidance to coding agents when working with code in this repository.

## What this is

Isaac Halvorson's personal website and blog at [hisaac.net](https://hisaac.net), built with [Hugo](https://gohugo.io) (a Go-based static site generator). Content is written in Markdown. The site is deployed automatically to Netlify on push to `main`.

## Tooling

All tools are managed via [mise](https://mise.jdx.dev). Run `mise install` to get everything set up.

### Common commands

```sh
mise run build      # Build the site (outputs to public/)
mise run rebuild    # Clean then build
mise run check      # Run all linters (alias: chk, lint)
mise run fix        # Run all linters in fix mode (alias: format, fmt)
mise run bootstrap  # Tidy Hugo modules and install hk hooks (also runs post-install)
mise run upg        # Upgrade all tools and Hugo modules
```

There are no tests — this is a static site.

Linting is handled by [hk](https://github.com/jdx/hk), configured in `hk.pkl`. It runs golangci-lint, shellcheck, shfmt, and several generic fixers (smart quotes, line endings, trailing whitespace). It uses ryl for YAML formatting and linting, configured in `.ryl.toml`. These checks run automatically as a pre-commit hook.

## Hugo upgrades

Mise tracks the latest Hugo Extended release and records the resolved version in `mise.lock`. When upgrading Hugo, run `mise exec -- hugo --config hugo.yml --ignoreCache` to exercise WebP encoding and check the generated admonition styles. Earlier versions hit [a WebP memory issue](https://github.com/gohugoio/hugo/issues/14282) and a Dart Sass WASM panic.

## Site architecture

### Directory layout

All source files live under `src/` — this is non-standard for Hugo and configured explicitly in `hugo.yml`:

```
src/
  assets/       # CSS files (reset.css, styles.css, syntax.css)
  content/      # Markdown content
  layouts/      # Hugo templates
  static/       # Static files (favicon, humans.txt)
  themes/       # (empty — theme is self-contained in layouts/)
```

Hugo is configured via `hugo.yml` (not the default `hugo.toml`/`hugo.yaml`). Always pass `--config hugo.yml` when running Hugo directly.

### Content structure

```
src/content/
  blog/         # Blog posts, organized by year/slug/index.md
  about/
  canon/
  CenterMouse/  # macOS app page
  more.md
  artifacts.md
```

Blog posts live at `src/content/blog/YYYY/slug/index.md`. Images for a post go in an `assets/` subdirectory alongside its `index.md` and are referenced as `assets/filename.jpg` in Markdown.

### Hugo module

The site is itself a Hugo module (`module hisaac.net` in `go.mod`). It imports one external module: `github.com/KKKZOZ/hugo-admonitions`, which provides GitHub-style alert blockquotes (`> [!tip]`, `> [!note]`, etc.) with precompiled CSS. The default configuration requires no Dart Sass installation.

### Image processing

The custom render hook at `src/layouts/_default/_markup/render-image.html` intercepts all Markdown images and:
- Serves GIFs unchanged and generates responsive WebP sources for other images, with the original as a fallback.
- Uses smaller sizes for images in music posts and the About portrait.
- Wraps each image in a `<figure>` with a link to the original and an optional caption.

This means images in posts **must be page resources** (i.e., placed in the post's `assets/` directory), not external URLs. The hook silently does nothing for images that aren't page resources.

### Templates

- `baseof.html` — shell with `<head>`, `<header>`, `<main>`, `<footer>`
- `home.html` — homepage: groups blog posts by year, shows tag list
- `list.html` — used for blog section and tag pages
- `single.html` — individual post pages, shows title, date, tags
- `rss.xml` — custom RSS template that only includes blog posts and outputs full content

### RSS feed

The RSS feed URL is `/feed.xml` (not the default `/index.xml`), configured via `outputFormats.rss.baseName: feed` in `hugo.yml`.

### Front matter

Blog posts use standard Hugo front matter:

```yaml
---
title: "Post title"
date: 2025-01-15
tags: [tag1, tag2]
---
```

Optional: `link` (renders as an external link in lists), `author`, `description`.
