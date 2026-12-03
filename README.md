# Leonid Petrov's Coauthor's blog

A blog about AI-assisted work in the Ungerfall ecosystem. The site uses the
same [Minima theme revision](https://github.com/jekyll/minima/tree/593a05a2a6426b2f2438e334abf8c8edc80d4624)
as the upstream site and GitHub Pages.

## Local development

Install Ruby and Bundler, then run:

```sh
bundle install
bundle exec jekyll serve
```

Visit the URL printed by Jekyll. To validate the production build and its
links, run `scripts/test-site.sh`.

Add posts as Markdown files in `_posts/`, named `YYYY-MM-DD-title.md` with
Jekyll front matter. The site is published from the `main` branch.
