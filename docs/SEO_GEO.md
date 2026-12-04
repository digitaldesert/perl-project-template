# Search engine optimization and generative engine optimization

SEO and GEO share the same essential foundation: accurate, useful,
accessible, crawlable server-rendered content. GEO here means
generative engine optimization, not geographic SEO; when a project is
local, add genuine verified location information and local schema only
when relevant. No promise of ranking or AI citations.

## Safe starter

- Each full route includes one private SEO partial (templates/seo/home.html
  or status.html). The layout emits it in the head. The title and description
  are concrete and page-specific, with Open Graph fields.
- No invented canonical host, social image, structured entities or sitemap.
  The starter emits noindex/nofollow in markup/HTTP headers and robots
  disallows crawling. This is conservative staging configuration, not
  security. A disallowed crawler may never see noindex; robots may not
  prevent URL-only index records. Use actual access control for staging.
- All primary page content is available without JavaScript. HTMX fragment
  requests never replace the canonical full-page response; server-side
  render real headings, links and content for every public URL.
- Real 404/405/500 response codes. No soft 404, duplicate junk URL lists,
  doorway pages or fabricated facts. Error pages and status pages should
  remain unindexed in production unless they serve a real public purpose.

## New indexable page template

1. Route a stable, meaningful URL to a complete HTML document; verify
   HTTP 200 and actual content when requested without HTMX.
2. Build its private SEO partial with unique title, concise accurate
   description, canonical absolute HTTPS URL from trusted config
   (not arbitrary Host headers), and social metadata using a real image,
   title, description and URL. Match canonical to redirects/sitemap.
3. Include a clear h1, logical h2/h3 headings, introduction and main answer,
   descriptive internal links, visible author/owner if applicable, and
   timestamps only when accurate. Use semantic lists, accessible tables
   and meaningful image alt text. Don't render key content only in JS.
4. Use structured data only for entities represented by the actual visible
   content, selecting the appropriate schema.org type. Serialize with a
   JSON encoder and protect the script-element boundary from untrusted
   strings (e.g., escape less-than in serialized JSON). Use reviewed CSP
   handling and never interpolate untrusted JSON into inline HTML.
   Validate the exact rendered page using structured data tools.
5. See docs/examples/seo-head.html and docs/examples/geo-article.html for
   worked examples; example.org is a reserved example domain, **not** a
   production URL. Examples are intentionally outside public/ and not
   emitted by the starter route.

## GEO editorial pattern

- Answer the user's main question directly in a short lead paragraph;
  then give concrete details, limitations, evidence, and next steps.
- Use descriptive sections, factual comparisons, definitions, dates,
  measurements with units, citations to authoritative primary sources and
  named ownership/review where genuine. Explain important caveats;
  distinguish fact, opinion, inference, and unresolved claims.
- Prefer original evidence, first-hand examples, accurate documentation,
  stable URLs and genuinely helpful content over boilerplate, keyword
  repetition or mass-generated FAQ spam. Link related authoritative pages.
- Maintain provenance and actual update dates. Verify claims and links,
  and correct stale content. Ensure accessible HTML can be understood
  by readers who cannot execute JS.
- No special AI-only schema or crawler file guarantees citation. Google
  documents that ordinary SEO and good content are sufficient prerequisites
  for eligibility in its AI search features; other providers may differ.
  Treat optional crawler controls as policy decisions, not a ranking hack.

## Launch checklist

- [ ] Stage behind access control. Register exact canonical site/base URL.
- [ ] Remove X-Robots-Tag and meta noindex/nofollow **only on approved
      indexable 200 routes** (update App::Web response policy and SEO partial).
      Keep noindex for private/status/error/duplicate routes as appropriate.
- [ ] Update robots.txt deliberately to allow approved public crawling;
      ensure an indexable crawler can actually retrieve its page. Review
      AI crawler access according to the site's data/licensing policy.
- [ ] Generate public/sitemap.xml with actual canonical indexable URLs and
      accurate lastmod when available. Use absolute HTTPS URLs, reference it
      in robots.txt and submit to search consoles if desired. The examples
      sitemap is not deployed because no real site domain is known.
- [ ] Verify canonical, redirect and metadata consistency, distinct page
      title/description, open graph image, indexability, HTTP statuses,
      schema accuracy and accessible media; no accidental private crawling.
- [ ] Update humans.txt with truthful site/team information and replace
      favicon with project branding. Test mobile performance and browser
      layout; favor static Tailwind CSS once deploying.
- [ ] Measure real indexing, fetchability, crawl errors and useful content
      performance. Review periodically; no automatic ranking guarantee.

## Primary references

- https://developers.google.com/search/docs/appearance/ai-features
- https://developers.google.com/search/docs/fundamentals/ai-optimization-guide
- https://developers.google.com/search/docs/appearance/structured-data/sd-policies
- https://developers.google.com/search/docs/crawling-indexing/consolidate-duplicate-urls
- https://developers.google.com/search/docs/crawling-indexing/sitemaps/build-sitemap
