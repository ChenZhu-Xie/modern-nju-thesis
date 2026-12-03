# retrofit sorting plugin

Vendored **only** `retrofit.wasm` and its MIT license from the official
[retrofit 0.3.0 package](https://packages.typst.org/preview/retrofit-0.3.0.tar.gz).
Upstream: [xkevio/retrofit](https://github.com/xkevio/retrofit).

SHA-256 of `retrofit.wasm`:
`ccb07f2ff78b7c28431171955aede92939dc8e64cc24c2aba48784d0bdabc802`

The local adapter `../../reading-bibliography.typ` uses `sorted_bib_keys`
to associate Typst's native numeric bibliography rows with keys. It preserves
the native bibliography's rich text and external links. The adapter does not
use upstream's page-deduplicated backlink presentation: every citation occurrence
gets its own return destination.

Tested with Typst 0.15.1 and GB/T 7714 numeric CSL. Upgrading the engine, WASM or
CSL layout requires rerunning the PDF destination tests. Upstream Typst source
was studied but is not vendored. See `../../../migration-section/README.md` for
the audit of all four reference repositories.
