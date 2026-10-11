# Weekly report verification

`verify.mjs` runs the actual 027 migration in isolated PGlite PostgreSQL,
with synthetic schema/fixtures only. It never connects to the hosted database.
The release fixture is anchored to 5–11 October 2026; update the fixture dates
when repeating this historical release check in another week.

Install the official `@electric-sql/pglite` package in a disposable directory,
then set `ATCHA_PGLITE_MODULE` to its `dist/index.js` and run the script.
No database files, private answers or server credentials are stored by it.

Validated for 1.0.4: reveal gate, couple timezone boundary, who perspective,
mutual AI consent and service-role ACLs, private report access, idempotent
archive, exact two-partner report notification routing.
