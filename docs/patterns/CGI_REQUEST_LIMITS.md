# Request admission, POST limits and bounded parsing

CORE. Read RFC 3875 sections 4.1.2, 4.2, 4.3.2 and HTTP semantics. CGI CONTENT_LENGTH is decimal octets; the server may supply further data after that many bytes. Never rely on EOF as the end of a CGI body. The HTTP server must reject ambiguous framing; CGI cannot reconstruct raw duplicate headers or defend against HTTP request smuggling on its own.

## Policy

The core-only starter accepts GET/HEAD only on existing read-only routes. Keep POST/PUT/PATCH/DELETE and uploads disabled until explicitly implemented; no universal POST handler. For enabled body routes, select policy from a trusted fixed route table, not client-supplied options. Use CGI_RESOURCE_BUDGETS as proposed ceilings. A body-free endpoint rejects positive length; a route requiring length rejects absent length (411); malformed length is 400, excessive valid length is 413. Check raw length syntax and digit count before numeric conversion; normalize leading zeros only within a small metadata budget. Bound route/query bytes, reject invalid escapes/ambiguous path normalization according to existing routing contract. Do not decode twice. Media check before parse (415); reject unsupported Content-Encoding rather than decompress automatically. Require route-specific content type and validate its parameters, charset and multipart boundaries with an approved parser. Reject oversized metadata before expensive string operations. Do not use arbitrary client headers as route or authorization evidence.

Use raw STDIN; repeatedly read min(remaining, chunk) until exactly length, handle short reads and errors. Do not drain excess or read one extra byte to test EOF. If parser owns STDIN, enforce the preflight and verify its own read/field/depth/upload budgets before invoking it; do not pre-read and then ask parser to read the same stream. For small forms, bounded buffer may be appropriate; for uploads, use an approved bounded streaming parser and private temporary storage. Configure parser limits before instantiation; verify exact module version and API. No handcrafted general-purpose multipart or JSON parser.

## Status contract

| Case | Status |
| --- | --- |
| Malformed metadata/body/truncated input | 400 |
| Unknown route | 404 or established concealment policy |
| Wrong method | 405 with actual Allow |
| Missing required body length | 411 |
| Body above route ceiling | 413 |
| Media/content coding unsupported | 415 |
| URI above server limit | 414 |
| Header fields too large | 431 where server supports; other safe 4xx may occur |
| Caller rate quota | 429, Retry-After when appropriate |
| Temporary service overload | 503, Retry-After when appropriate |

Do not expose implementation details in errors. A rejected HEAD has no response body. Server-generated error status may differ from direct CGI; test both.

## Parser and upload budgets

Count parameters, duplicates, name/value bytes, nested depth, total nodes and decoded bytes. Reject unsupported charsets and invalid UTF-8; preserve byte vs character distinctions. Validate multipart part count, header sizes, per-file and aggregate bytes, filename length, decoded content, image dimensions/pixels, archive expansion count/bytes and extraction paths. Use private temp directory, restrictive permissions, safe generated names, clean partial files on failure, quota plus periodic cleanup outside CGI. No active/executable uploads, archives by default, or direct publication. Authorization and quota before expensive conversion; do not fetch remote media from arbitrary URLs. See SECURITY and [OWASP File Upload](https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html).

## Reference example

See `examples/cgi-security/` for a standalone, core-only admission guard and Test::More tests. It is not wired into the starter and intentionally does not parse URL encoding, JSON, multipart, authenticate or emit responses. Reuse an existing request abstraction if present; adapt and test in real entry point before deployment. The sample checks metadata and buffers only small bodies (<=1 MiB); larger uploads require a bounded streaming parser. Slow input needs provider read deadlines, not just byte limits. [RFC 3875](https://www.rfc-editor.org/rfc/rfc3875), [RFC 9110](https://www.rfc-editor.org/rfc/rfc9110).
