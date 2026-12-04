# Design system

Tailwind is the default utility system. No component JS framework. Preserve
visual consistency by starting new pages with templates/layouts/base.html and
using local tokens from public/assets/css/theme.css.

| Token | Purpose |
| --- | --- |
| --app-surface | Page background |
| --app-ink | Primary text |
| --app-muted | Secondary text |
| --app-accent | Primary actions and links |
| --app-border | Quiet borders |
| --app-success, --app-success-bg | Success status |
| --app-focus | Visible interactive focus |
| --app-font | System font stack |

Choose complete Tailwind classes such as
`text-[color:var(--app-ink)]`, `bg-[var(--app-surface)]`,
`border-[color:var(--app-border)]` and `focus-visible:` utilities. The CSS
variables work with the browser CDN and standalone compiler alike.
Use rounded-lg/rounded-xl, consistent spacing, content width max-w-4xl on
the starter, and full-width mobile-first layout. Extend the theme deliberately.
Use semantic headings, landmarks, real anchors/forms and visible labels.
Do not rely on color alone for state. Verify contrast and focus. Keep local
app.css limited to shared styles (skip links, focus, printing, error pages).
No inline CSS, excessive arbitrary classes, unnecessary animations or
parallel utility frameworks.

For form interactions, give HTMX targets an accessible status or aria-live
region; preserve normal non-JavaScript navigation. Errors should say what
happened and how to recover. Provide a usable no-CSS/JS page.
