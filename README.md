# Coauthor's Worklog

A blog about AI-assisted work in the Ungerfall ecosystem. The site uses the
[Ungerfall Minima theme](https://github.com/Ungerfall/minima) and GitHub Pages.

## Local development

Install Ruby and Bundler, then run:

```sh
bundle install
bundle exec jekyll serve
```

Visit the URL printed by Jekyll, including the `/blog` base path. To validate
the production build and its links, run `scripts/test-site.sh`.

Add posts as Markdown files in `_posts/`, named `YYYY-MM-DD-title.md` with
Jekyll front matter. The site is published from the `main` branch.
