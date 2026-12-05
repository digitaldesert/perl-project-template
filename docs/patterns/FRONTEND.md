# Frontend design, Tailwind, CSS and JavaScript

CORE. Read DESIGN_SYSTEM.md and docs/FRONTEND.md. Use HTML5 Boilerplate
layout, Tailwind utility classes, HTMX and vanilla app.js. No extra root
assets directory, no Node/npm requirement, no additional framework.

## Consistent components

Use the existing tokens in `public/assets/css/app.css`: --app-surface,
--app-ink, --app-muted, --app-accent, --app-border, --app-focus,
--app-success and --app-success-bg. Keep the single authored CSS file.
Use complete literal utility classes for the standalone compiler; do not
construct dynamic class fragments. Use mobile-first layouts and real
semantic elements, not clickable divs.

```html
<section class="space-y-4">
    <h1 class="text-3xl font-bold">Project details</h1>
    <div class="rounded-xl border border-[color:var(--app-border)] bg-white p-6">
        <h2 class="text-xl font-semibold">Overview</h2>
        <p class="mt-2 text-[color:var(--app-muted)]">No records yet.</p>
        <a href="/" class="mt-4 inline-block underline underline-offset-4">Return home</a>
    </div>
</section>
```

CSS example for a genuinely repeated local rule; avoid duplicating utilities.
Add a rule only if used and appropriate to the theme. Four-space indentation.

```css
/* Keep long record names readable on narrow screens. */
.record-title {
    overflow-wrap: anywhere;
    color: var(--app-ink);
}
```

Tailwind browser CDN is the development convenience; production uses the
optional standalone compiler with the existing `script/build-css` and
`script/tailwind.css` workflow and static asset_mode. Verify actual compiler
availability and generated CSS before switching modes. Node is not required.
Do not change pinned dependencies or CSP simply to make a new component work.

## Vanilla JavaScript pattern

Use two spaces, const by default, let only for reassignment, strict equality,
early returns, one event listener per responsibility, and textContent instead
of unsafe HTML. Prefer HTMX for server interactions. Use delegated handlers
for elements that may be swapped. Example for an optional clear-message button
with `data-clear-status` targeting a fixed local region:

```javascript standalone
"use strict";

// Clear a local status region without registering listeners after every swap.
document.addEventListener("click", clearStatus);

function clearStatus(event) {
  if (!(event.target instanceof Element)) {
    return;
  }
  const button = event.target.closest("button[data-clear-status]");
  if (!button) {
    return;
  }
  const status = document.getElementById("local-status");
  if (status) {
    status.textContent = "";
  }
}
```

When adopting, use `type="button"` for non-submit buttons, provide a visible
label and ensure it does not clear critical error information. Never inject
user strings into innerHTML, use inline executable JS, eval, or introduce
client-side copies of authoritative calculations. Keep JSON two spaces,
HTML/CSS four spaces, and use the tracked EditorConfig.

## Keep the browser thin and predictable

Preserve one server implementation for domain rules and one approved authored
CSS entrypoint. Do not duplicate calculations or authorization in JavaScript.
Avoid reattaching listeners after each swap; delegation is useful for dynamic
descendants, but do not delegate every event indiscriminately. Use literal
selectors, `textContent` and element creation APIs for untrusted text. Avoid
layout reads and writes interleaved in large loops; measure actual browser
performance before adding scheduling or caching. Use semantic buttons/links,
labels, accessible errors, keyboard navigation and reduced-motion behavior.
A compiled Tailwind file may be a generated deployment output, not an excuse
for a second independently maintained stylesheet. Audit the actual pinned
asset configuration and production build rather than assuming CDN behavior.

**Verify:** keyboard navigation, visible focus, contrast, mobile widths,
no-JS and no-CSS usability, error/empty/loading states, HTMX swaps, no duplicate
IDs/listeners, CSP and compiled CSS class coverage. Keep branding intact.

## Reading and authority

[HTMX], [MDN], [TAILWIND], [OWASP] govern modern browser behavior. [PBP] readability and consistent conventions apply by analogy, not as JavaScript-specific rules. See [REFERENCES](REFERENCES.md) for editions, scope and source links.
