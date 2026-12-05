# HTMX interactions and progressive enhancement

MIXED. HTMX is an enhancement to ordinary HTTP, not a separate application.
Use a real href or form method/action, server-rendered fragments, explicit
hx-target/hx-swap and shared server logic. Keep JavaScript in app.js.

## Canonical read-only interaction (already implemented)

See templates/home.html, templates/status.html and templates/partials/status.html.

```html
<a href="/status" hx-get="/status" hx-target="#status-result" hx-swap="innerHTML"
   class="inline-block rounded-lg bg-[var(--app-accent)] px-4 py-2 font-semibold text-white">
    Check status
</a>
<div id="status-result" aria-live="polite" aria-atomic="true"></div>
```

App::Web::dispatch returns the shared partial for HX-Request: true and a full
page otherwise. The common headers include Vary: HX-Request and no-store.
The actual starter uses no history cache, same-origin requests, disabled eval
and script swaps; preserve those security defaults. Never treat HX-Request
as proof of a trusted client. The ordinary link works without JavaScript.

## Optional form pattern

Requires a real dynamic renderer, parser, authorization, CSRF and POST route.
This TTerse example is illustrative, not a feature currently in the starter.
The CSRF field name must match the chosen implementation.

```html
<div id="note-panel">
    <form method="post" action="/notes" hx-post="/notes"
          hx-target="#note-panel" hx-swap="innerHTML" class="space-y-4">
        <input type="hidden" name="csrf_token" value="{% csrf_token %}">
        <div>
            <label for="note-title" class="block font-medium">Title</label>
            <input id="note-title" name="title" type="text" required maxlength="120"
                   class="mt-1 w-full rounded-lg border border-[color:var(--app-border)] p-2">
        </div>
        <button type="submit"
                class="rounded-lg bg-[var(--app-accent)] px-4 py-2 font-semibold text-white">
            Save note
        </button>
    </form>
    <p role="status" aria-live="polite"></p>
</div>
```

Success: ordinary POST returns a 303 to the safe canonical GET; HTMX returns
200 with the replacement **inner contents** of #note-panel (do not nest a
second identical ID), or a deliberate same-origin HX-Redirect response.
Validation: return full page or fragment with 422 and preserve safe submitted
fields, accessible field errors and recovery guidance. HTMX does not normally
swap 4xx/5xx; if swapping 422, explicitly configure the installed version's
response behavior or a tightly scoped beforeSwap handler. Do not make every
error 200 or globally enable error swaps merely to get validation to display.
CSRF/authorization errors must not be mistaken for successful content.

Example optional app.js handler, **only** if the notes endpoint guarantees
that 422 returns safe panel content and real browser testing confirms it:

```javascript
// Swap only the approved validation response for the notes panel.
document.addEventListener("htmx:beforeSwap", handleNoteValidation);

function handleNoteValidation(event) {
  const detail = event.detail;
  if (!detail || !detail.xhr || !detail.target
      || detail.xhr.status !== 422 || detail.target.id !== "note-panel") {
    return;
  }
  detail.shouldSwap = true;
  detail.isError = false;
}
```

Verify detail fields with the actual pinned HTMX version. A missing or invalid
target must be handled safely. Add a visible local pending state where useful;
prevent double submission on the server using the appropriate idempotency or
transaction contract, not merely a disabled button. Keep CSRF token and
validation behavior equivalent between HTMX and conventional forms.

## Swap and concurrency contracts

Define full-page and fragment representations explicitly, including any cache
variation on HX-Request and other headers actually used to select content.
`Vary` does not make private responses safe for shared caches. Return the
expected DOM subtree; never duplicate IDs or nest a second form. Use stable
field IDs and accessible errors with `aria-invalid` and `aria-describedby`.
If a validation response swaps away the active control, restore focus to a
meaningful field or error summary using the existing app.js convention.

Where several controls send overlapping requests, choose a documented
`hx-sync` policy if supported by the pinned version. Aborting a browser
request does not prove the server aborted its write. A server-side version or
idempotency key and DB constraint govern correctness. The optional beforeSwap
example assumes only the authorized notes endpoint ever returns the indicated
422 content to this panel; if reused, verify the initiating element/route
contract as well, not merely a target ID. Never rely on client metadata for
authorization.

**Verify:** full page, fragment, Vary, no-JS form, success/error status, 422
swap behavior, focus/announcements, repeated submission, stale response,
network failure, history/back behavior, CSRF and authorization. Test in a real
browser in addition to dispatch tests.

## Reading and authority

[HTMX], [HTTP], [OWASP] are the relevant authorities; the classic Perl books predate HTMX. [PBP] interface consistency is a transferable design principle. See [REFERENCES](REFERENCES.md) for editions, scope and source links.
