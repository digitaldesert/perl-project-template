# Reference library and evidence hierarchy

Revision 2.0, 2026-12-04. These are reading pointers and sources of engineering
principles, not reproduced book recipes. The review used publicly accessible
Modern Perl chapters, publisher descriptions/contents/previews and technical
documentation; it did not have full-text access to every commercial book.
Chapter/topic links identify relevant reading, not a claim that each book
endorses each local rule. All examples are original adaptations or revisions
of the supplied pattern library.

## Perl literature

| ID | Publication | Relevant reading and access |
| --- | --- | --- |
| MP | chromatic, *Modern Perl*, 4th ed. (2016) | [Online edition](https://www.modernperlbooks.com/books/modern_perl_2016/); language, [functions](https://www.modernperlbooks.com/books/modern_perl_2016/05-perl-functions), [objects](https://www.modernperlbooks.com/books/modern_perl_2016/07-object-oriented-perl), [style and efficiency](https://www.modernperlbooks.com/books/modern_perl_2016/08-perl-style-efficiency). Public chapters and contents available. |
| LP | Randal L. Schwartz, brian d foy, Tom Phoenix, *Learning Perl*, 8th ed. (2021) | [Publisher contents/preview](https://www.oreilly.com/library/view/learning-perl-8th/9781492094944/); scalar/list context, hashes, subroutines, regex, filehandles. Check newer syntax against 5.26.3. |
| OOP | Damian Conway, *Object Oriented Perl* (1999) | [Manning description](https://www.manning.com/books/object-oriented-perl); native object model, classes, inheritance and encapsulation. Historical syntax needs adaptation. |
| PC | Tom Christiansen and Nathan Torkington, *Perl Cookbook*, 2nd ed. (2003) | [Publisher contents/preview](https://www.oreilly.com/library/view/perl-cookbook-2nd/0596003137/); strings, arrays, hashes, I/O, regex, subroutines and database recipes. |
| MASTER | brian d foy, *Mastering Perl*, 2nd ed. (2014) | [Publisher contents/preview](https://www.oreilly.com/library/view/mastering-perl-2nd/9781449364946/); advanced regex, secure programming, [ch. 4 profiling](https://www.oreilly.com/library/view/mastering-perl-2nd/9781449364946/ch04.html), [ch. 5 benchmarking](https://www.oreilly.com/library/view/mastering-perl-2nd/9781449364946/ch05.html). |
| ALG | Jon Orwant, Jarkko Hietaniemi, John Macdonald, *Mastering Algorithms with Perl* (1999) | [Publisher contents/preview](https://www.oreilly.com/library/view/mastering-algorithms-with/1565923987/); data structures, [ch. 4 sorting](https://www.oreilly.com/library/view/mastering-algorithms-with/1565923987/ch04.html), searching and numerical algorithms. |
| PBP | Damian Conway, *Perl Best Practices* (2005) | [Publisher contents/preview](https://www.oreilly.com/library/view/perl-best-practices/0596001738/); ch. 2–8 conventions/expressions/control flow, [ch. 9 subroutines](https://www.oreilly.com/library/view/perl-best-practices/0596001738/ch09.html), ch. 10–12 I/O/references/regex, [ch. 13 error handling](https://www.oreilly.com/library/view/perl-best-practices/0596001738/ch13.html), ch. 15–18 OO/modules/testing. |
| IP | Randal L. Schwartz, brian d foy, Tom Phoenix, *Intermediate Perl*, 2nd ed. (2012) | Further reading: references, complex data structures, objects and testing; see [official Perl books list](https://perldoc.perl.org/5.26.3/perlbook). |
| DBI-BOOK | Alligator Descartes and Tim Bunce, *Programming the Perl DBI* (2000) | Further reading on DBI architecture and transactions; see [official Perl books list](https://perldoc.perl.org/5.26.3/perlbook). Use actual driver docs for current semantics. |
| REGEX | Jeffrey E. F. Friedl, *Mastering Regular Expressions*, 3rd ed. (2006) | Further reading on matching engines and backtracking; see [Perl Best Practices bibliography](https://www.oreilly.com/library/view/perl-best-practices/0596001738/ape.html). |

## Technical authorities and follow-up documentation

Use the installed version where applicable; these links to upstream documentation
are not a claim that every release is compatible with Perl 5.26.3. The exact
Perl 5.26.3 feature, subroutine, Unicode, security and performance pages were
consulted; other linked pages provide focused follow-up reading.

| ID | Source | Scope |
| --- | --- | --- |
| PERLDOC | [Perl 5.26.3 documentation](https://perldoc.perl.org/5.26.3/perltoc) | Runtime syntax and semantics; prefer exact-version pages |
| DBI | [DBI POD](https://metacpan.org/pod/DBI) | Errors, binds, result contracts, transactions |
| SQLITE-DRIVER | [DBD::SQLite POD](https://metacpan.org/pod/DBD::SQLite) | Driver and SQLite engine behavior |
| SQLITE | [Transactions](https://www.sqlite.org/lang_transaction.html), [UPSERT](https://www.sqlite.org/lang_upsert.html), [RETURNING](https://www.sqlite.org/lang_returning.html), [STRICT tables](https://www.sqlite.org/stricttables.html), [WAL](https://www.sqlite.org/wal.html) | Engine features, locking and schema; match installed engine |
| CGI | [RFC 3875](https://www.rfc-editor.org/rfc/rfc3875) | CGI gateway, request and response contract |
| HTTP | [RFC 9110](https://www.rfc-editor.org/rfc/rfc9110), [RFC 9111](https://www.rfc-editor.org/rfc/rfc9111) | HTTP semantics and caching |
| OWASP | [Cheat Sheet Series](https://cheatsheetseries.owasp.org/) | Current web security; use relevant validation, XSS, CSRF, session, file upload and SQL injection guidance |
| XSLATE | [TTerse POD](https://metacpan.org/pod/Text::Xslate::Syntax::TTerse), [Text::Xslate](https://metacpan.org/pod/Text::Xslate) | Syntax, rendering and escaping; verify configured release |
| HTMX | [Documentation](https://htmx.org/docs/) | Swaps, synchronization, response handling and security; match pinned version |
| MDN | [Web platform documentation](https://developer.mozilla.org/en-US/docs/Web) | Browser APIs, accessibility and markup |
| TAILWIND | [Documentation](https://tailwindcss.com/docs) | Compiler and class detection; match pinned version |
| SEO | [Google Search Central documentation](https://developers.google.com/search/docs) | Indexing and metadata, not private-data security |

## Resolving conflicting guidance

- Language compatibility: versioned Perldoc and target runtime evidence.
- Security and protocols: maintained authoritative guidance and actual versions;
  older cookbook examples do not authorize insecure APIs or algorithms.
- Readability: project conventions and relevant literature; explicit contracts
  take precedence over shorter code. The signature preamble, PascalCase split
  namespaces, one stylesheet, layer boundaries and no Level 3 automated tuning
  are project choices, not universal book rules.
- Performance: algorithmic cost is a prediction; actual speed requires a
  representative measurement. Do not generalize warm-loop results to CGI.
- When source evidence is missing, identify it as a recommendation or further
  reading. Do not invent page numbers, quotations or benchmark outcomes.

## Revision 3 authorities

- [Apache 2.4 core directives](https://httpd.apache.org/docs/2.4/mod/core.html): body ceiling and directive contexts.
- [Apache mod_reqtimeout](https://httpd.apache.org/docs/2.4/mod/mod_reqtimeout.html): slow-client protection, server/vhost context.
- [Apache security tips](https://httpd.apache.org/docs/2.4/misc/security_tips.html): resource exhaustion and server hardening.
- [RFC 3875](https://www.rfc-editor.org/rfc/rfc3875): CGI byte length and read contract.
- [OWASP Denial of Service](https://cheatsheetseries.owasp.org/cheatsheets/Denial_of_Service_Cheat_Sheet.html), [Input Validation](https://cheatsheetseries.owasp.org/cheatsheets/Input_Validation_Cheat_Sheet.html), [File Upload](https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html): layered limits and abuse mitigation. Specific budget numbers in revision 3 are project proposals, not prescribed by these sources.
