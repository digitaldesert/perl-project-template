# Frontend: HTML5, Tailwind and HTMX

The starter is HTML-first, with progressive enhancement and zero Node/npm
installation. It borrows useful H5BP conventions without bringing in
Webpack, bundled demo content, legacy browser boilerplate or duplicate
CSS reset systems.

## Default CDN mode

- Tailwind browser 4.3.0: templates/partials/tailwind-cdn.html.
- HTMX 2.0.11: templates/layouts/base.html, pinned with official SHA-384 SRI.
- One authored public/assets/css/app.css: comment-separated :root theme tokens
  and shared styles, usable in either asset mode. No separate theme.css or root assets/.
- Custom JS: public/assets/js/app.js.
- Private page fragments: templates/partials, metadata: templates/seo.

The browser compiler needs a network connection and injects style elements,
so development CSP permits inline styles but never inline executable
scripts or unsafe-eval. Tailwind browser URL is pinned, but no SRI value
has been invented; before trusting production third-party bytes, verify
their exact digest or self-host. Use staged devtools to verify that the
CDN and CSP are compatible with browsers used by your audience.
If the CDN fails, the HTML remains navigable and local base styles remain.

The HTMX meta config disables eval, scripts in swaps, generated indicator
styles and history caching, restricting requests to the same origin. Keep
those controls unless a specific reviewed feature requires a change.
The status link has ordinary href, hx-get, hx-target, and hx-swap;
the response includes Vary: HX-Request and Cache-Control: no-store.
Do not use HTMX for security decisions or rely on client validation.
Use the same fragment for full-page and HTMX rendering.

## Optional production CSS without Node

Tailwind officially intends its Play CDN for development only.
For production use the standalone executable from the official release
page: https://github.com/tailwindlabs/tailwindcss/releases/tag/v4.3.0 .
Choose your local architecture, verify the download according to your
organization's supply-chain procedure, name it tailwindcss, make executable
and place on PATH. (It embeds the tooling; no separately installed Node
or npm is needed.)

```sh
tailwindcss --help
./script/build-css
test -s public/assets/css/tailwind.css
```

The private compiler input is script/tailwind.css, scanning private templates,
public JS and static error pages. Complete utility names must occur as
literal strings so the compiler discovers them. If adding source locations,
update @source paths and recompile. Generated CSS can be committed for
an SFTP-only host; never hand-edit it. Update the :root section of app.css rather than
duplicating tokens in compiler input. Set asset_mode to static and verify.
The CGI then emits the local CSS link and tightens style-src to 'self'.
Only compiled CSS, not tooling, is deployed to production.

If self-hosting HTMX, obtain the same official version, verify its digest,
include its license, place under public/assets/vendor, update the layout
URL and CSP, and test. Do not use an unpinned latest URL.
CDN availability, privacy, CSP and supply-chain review remain important
even with a pinned version.

## Rendering and formatting

Follow CODING_STANDARDS.md: four-space HTML/.tx/CSS, two-space JS/JSON,
no generic formatter over TTerse, preserve escaping, IDs, inputs, layout
and event bindings. The starter is static .html composition. Derived
projects with Text::Xslate use the approved actual TTerse configuration
(.tx, {% and %} delimiters), common layout/header/footer and escaped values.
Verify the real renderer and route contracts rather than assuming Mojito is
installed. Keep CSS tokens and shared rules in app.css and JS in app.js.

## References

- https://tailwindcss.com/docs/installation/play-cdn
- https://tailwindcss.com/docs/installation/tailwind-cli
- https://tailwindcss.com/docs/detecting-classes-in-source-files
- https://htmx.org/docs/
- https://github.com/h5bp/html5-boilerplate
