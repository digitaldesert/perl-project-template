# Templates, rendering and SEO/GEO

MIXED. The actual v3 starter uses fixed trusted HTML slots in App::Web->_page.
Do not interpolate request data into those slots or implement a home-grown
escaping engine. For dynamic applications adopt an approved renderer such as
Text::Xslate with TTerse, verifying the project configuration and autoescaping.

## Core-only page pattern

A new fixed page follows `templates/home.html` and `templates/seo/home.html`.
The layout already supplies document shell, nav, footer, asset references,
main landmark, skip link and HTMX config. Page content supplies one h1 and no
second document shell. Select file names using fixed route mappings only.

```html
<section class="space-y-4">
    <h1 class="text-3xl font-bold">About this project</h1>
    <p class="text-[color:var(--app-muted)]">A short, factual description.</p>
    <a href="/" class="underline underline-offset-4">Return home</a>
</section>
```

Matching trusted metadata file (example, starter still non-indexable):

```html
<title>About this project</title>
<meta name="description" content="A short, factual description of the project.">
<meta name="robots" content="noindex, nofollow">
```

Set actual site/domain and metadata in configuration before public release.
Use a trusted configured origin for canonical URLs, never raw HTTP_HOST.
For private apps do not put sensitive titles or content in social metadata.

## Optional TTerse dynamic view

This is an illustrative TTerse fragment, for an approved installation with
HTML escaping and `{% %}` delimiters configured. It is not compatible with
v3's static-slot loader. `page_title`, `notes` and field values must be supplied
by the controller; the actual layout/wrapper convention comes from the project.

```html
<section class="space-y-4">
    <h1 class="text-3xl font-bold">{% page_title %}</h1>
    <ul class="space-y-2">
        {% FOREACH note IN notes %}
            <li class="rounded-lg border border-[color:var(--app-border)] p-4">
                {% note.title %}
            </li>
        {% END %}
    </ul>
</section>
```

Escape text and attributes via the renderer, validate URL schemes separately,
and serialize JSON using an approved encoder appropriate for its embedding
context (HTML escaping alone does not safely embed arbitrary JSON in a script).
Do not mark user input raw or interpolate it into executable JS, CSS or markup.
Do not dynamically choose a template path from a user-supplied URL.

## Public vs private content

Public pages: unique meaningful titles/descriptions, one coherent heading
hierarchy, canonical URLs, factual Open Graph metadata, structured data that
matches visible content, crawlable anchor links, accurate 404/500 statuses,
sitemap of actual public canonical pages, updated robots policy after launch.
GEO: useful answers, verifiable facts, clear provenance, structured readable
content and consistent entity naming. No invented AI ranking tricks.

Private/development pages: authentication where needed plus noindex controls;
no sitemap or public sharing metadata for protected records. Check header,
meta and robots policy together when launching public pages. Crawlers blocked
by robots may not see a noindex tag; neither is authentication.

## Rendering contract and work reduction

Pass a small explicit view model, not the DB handle, full request, session or
arbitrary domain object. Fetch needed data before rendering; avoid hidden SQL
and repeated formatting inside template loops. Build deterministic URL and
metadata values from trusted configuration. HTML escaping is necessary but not
sufficient for URL, script, CSS and JSON contexts. Prefer data attributes with
escaped plain values and external app.js over interpolating executable code.
Validate URL schemes and local paths. JSON inside script data needs a serializer
policy that prevents `</script>` breakout; do not mark arbitrary data as raw.

Verify TTerse delimiters and autoescape against the installed Text::Xslate
version, including attributes, undef, non-ASCII and already-safe values. A
persistent on-disk template cache is optional, needs a private writable path,
version/invalidation policy and measured fresh-CGI benefit. Do not cache private
rendered pages globally. `Content-Length`, if emitted, counts encoded bytes.
Public indexing/SEO must not override private-data or noindex policy.

**Verify:** layout slot completion, escaped hostile strings in dynamic views,
valid metadata, correct canonical host, no duplicate document shell, noindex
policy and correct response codes. Keep public error pages CDN-independent.

## Reading and authority

[PBP] interface and module separation as background. [XSLATE], [OWASP], [HTTP] govern actual rendering and response behavior; [SEO] for search-specific guidance. See [REFERENCES](REFERENCES.md) for editions, scope and source links.
