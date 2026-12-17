# Security review

The base is the OWASP Code Review Guide v2 (2017), restated for any language. Rules marked *(current practice)* fill gaps where the guide is silent or dated.

## 1. Method

1. **Context first.** Establish what data the change touches, which roles can call it, whether it is internet-facing or authenticated, and what regulation applies. Review depth scales with exposure × value of loss × regulation. Read line by line anything involving auth, tokens, crypto, payments, uploads, parsing, outbound URLs, admin functions or unauthenticated endpoints. [OWASP "A Risk Based Approach"]
2. **Attack surface.** Does the diff add an endpoint, input, role, job, CLI entry, upload or stored PII? Each one needs a justification, authentication and limits. [OWASP "Reducing the attack surface"]
3. **Trace each source to its sinks,** and ask on every path:
   - Is input validated server-side against an allowlist?
   - Is output encoded for its context?
   - Is the caller authorised for this object and this function?
   - Does it fail closed?
   - Is anything decoded a second time after the check?

   Also trace in reverse: from each sink back to its inputs, and from each secret forward to logs, URLs, responses and storage.
4. **Use the shared security module** instead of writing a new local validator, auth check, hash or encoder. Then review the control itself for bypasses: exclusion lists, skipped HTTP verbs, single decoding.
5. **Scanners find candidates, not logic flaws.** "SAST passed" is no evidence for an authorization or workflow change.

**Sources (untrusted):**
- HTTP path, query, body, headers and cookies; hidden fields; dropdown values
- Uploaded files: name, type, contents, metadata
- Webhooks and third-party responses; queue and event payloads
- Data other users wrote to the DB or cache
- Files, CLI args, env and config
- `postMessage`, WebSocket and SSE data; `location`, `document.referrer` and `window.name`; deep links

**Sinks:**
- SQL, NoSQL and raw ORM queries
- Shell and process exec; `eval`, `new Function` and template compilation; reflection by name
- Filesystem paths; outbound HTTP fetches
- HTML output and `innerHTML`; response headers and `Location`
- Deserializers and XML parsers; LDAP and XPath
- Log writers; email and SMS sends
- Authorization decisions; ORM model binding
- Regexes built from input; native memory copies
- Money and inventory updates

## 2. Rules

### Injection

- ⭐ **Parameterize every query.** Flag string concatenation or interpolation of request-derived data into SQL, HQL or NoSQL, including ORM raw or native escape hatches and stored procedures that concatenate. Identifiers (column names, ORDER BY) come from an allowlist.
- **Escaping helpers are not parameters.** Neither is an ORM used through string building.
- **Conditionally assembled WHERE clauses** can drop every filter and return the whole table. Require at least one filter or scope, and always scope by owner.
- ⭐ **No untrusted data reaches a shell, `eval`, `new Function`, `setTimeout(string)` or a template compiler.** Call binaries with an argument array and a fixed path. Allowlist the arguments.
- **Treat LDAP filters, XPath, template source, email and HTTP headers (CRLF) and log lines as injection sinks.** Use each one's own escaping or parameterization; strip CR and LF.
- **XML parsers** disable DTDs and external entities on untrusted input, and validate against a schema. *(current practice: parser flags)*
- **Never deserialize untrusted bytes into object graphs** (native, pickle, unsafe YAML). Use data-only formats with schema validation. *(current practice)*
- **Parse JSON with a parser,** never `eval`.

### Input validation

- ⭐ **Validate on the server:** type, length, format and range, by allowlist. Client-side checks are UX only. Reject bad input rather than "cleaning" it.
- **Validate every boundary:** headers, cookies, hidden fields, dropdown values, file contents, inter-service messages and config. The UI constraining a value is no protection.
- **Canonicalize first, then validate the final form, once.** Watch for double encoding (`%252e%252e%252f`).
- **Validate URLs by parsing them:** require http(s) and compare the exact host against an allowlist. `startsWith` and `contains` checks are bypassable.
- **Keep regexes simple and anchored, and test them,** including against catastrophic backtracking.
- **Business validation too:** quantities, prices and offsets get range checks. Write overflow-safe checks (`offset > size - len`). Look prices up server-side.

### Output and XSS

- ⭐ **Encode for the exact output context** (HTML body, attribute, JS, URL, CSS). Flag untrusted data reaching:
  - `innerHTML`, `outerHTML`, `document.write` or `.html()`;
  - raw template directives (`dangerouslySetInnerHTML`, `v-html`, `|safe`, `{{{ }}}`, `Html.Raw`);
  - inline handlers, or `href`/`src` that could take `javascript:`.

  Use auto-escaping, `textContent` and value-only `setAttribute`. Rich text goes through a vetted sanitizer.
- **Quote attributes and avoid nested contexts** (data inside an `onclick` string).
- **Don't disable framework protections** such as auto-escaping or request validation without a documented reason.
- **Headers:** a strict CSP (no `unsafe-inline` or `unsafe-eval`), `nosniff`, `frame-ancestors`, HSTS. `X-XSS-Protection` is obsolete. *(current practice)*

### Authentication and sessions

- ⭐ **Passwords use a slow salted hash:** Argon2id, scrypt or bcrypt *(current practice)*. Never store them reversibly, and never log or return them.
- **TLS everywhere** credentials or session tokens travel, including internal calls. Cookies carry `Secure`.
- **Generic auth failures:** the same message, status, shape and timing for "no user" and "wrong password". Reset flows don't reveal whether an account exists.
- **Throttle** login, reset, OTP and any endpoint that sends email or SMS, per account and per IP, including for unknown usernames.
- **Reset and out-of-band tokens:**
  - sent only to the stored contact, never to one taken from the request;
  - CSPRNG-generated and stored hashed;
  - short-lived and single-use;
  - followed by a notification to the user on change.
- **Step-up auth** (re-authentication or MFA) for password, email, payout and role changes.
- ⭐ **Session ids** come from a CSPRNG, are opaque and generated by the server, and are rotated on login and privilege change. Destroy them server-side on logout. Cookies get `HttpOnly`, `Secure` and `SameSite`. Ids never go in URLs. Idle and absolute timeouts are set.
- **Tokens:** compare secrets and MACs in constant time. JWTs are verified for algorithm (no `none`), signature, expiry, issuer and audience. *(current practice)*
- **Never log credentials, tokens, session ids or auth headers.**

### Authorization

- ⭐ **Object-level (IDOR):** every record loaded by a client-supplied id is scoped to the caller (`WHERE id=? AND owner_id=?`) or checked after the load. Check child ids, not just the parent. Return a uniform 404/403. Never remove a scope filter to "fix" a bug.
- ⭐ **Function-level:** every route, resolver, consumer, admin action and CLI command has a guard. Deny by default, check centrally, check at every step of a multi-step flow, and check before any side effect. Remove dead or test routes.
- **Never trust client-sent identity or roles** (body, header, unverified claims, hidden fields, JS checks).
- ⭐ **Mass assignment:** bind requests to explicit input DTOs. Never spread a body into a model that also holds role, price, owner, status or limit fields.
- **Stop after a failed check:** a `return` or `throw` must follow every redirect, 401 or 403.
- **Least privilege** for the DB user, process user and service accounts.

### CSRF and cross-origin

- ⭐ **Cookie-authenticated state changes need a CSRF defence:** a synchronizer or signed double-submit token, `SameSite` cookies, an Origin/Referer check, or a required custom header. POST-only, multi-step flows and secret cookies don't count. Not needed for bearer-token APIs that use no ambient credentials.
- **A GET never changes state.** Link scanners and prefetchers follow links.
- **CORS** uses an exact-origin allowlist. Never reflect `Origin`, and never combine `*` with credentials. CORS is not access control.
- **`postMessage`** sends to an exact target origin. Receivers compare `event.origin` exactly (never `indexOf`) and validate the data.
- **WebSockets and SSE** authenticate on connect, check Origin, use `wss://`, and treat messages as data.

### Secrets, crypto, data protection

- ⭐ **No hardcoded keys, passwords, tokens or connection strings** in code, committed config or client bundles. Inject them from a secret store, and rotate any that were exposed.
- **Never roll your own crypto.** Use AEAD ciphers (AES-GCM or ChaCha20-Poly1305) with a fresh nonce each time, and no ECB or static IV. Never use DES, 3DES, RC4, or MD5 or SHA-1 for security. RSA keys are 2048 bits or more. TLS is 1.2 or higher. *(current practice for specifics)*
- **Security randomness comes from a CSPRNG** (`crypto.randomBytes`, `secrets`, `SecureRandom`): tokens, OTPs, reset links, salts, nonces. Never `Math.random` or time seeds.
- **Verify TLS certificates and hostnames.** Never `verify=False`, `rejectUnauthorized:false` or trust-all managers.
- **Minimise stored PII and encrypt it at rest.** No sensitive data in URLs. Sensitive responses get `Cache-Control: no-store`.
- **Keep secrets and authorization out of client code and `localStorage`.**

### Errors, logging, detection

- **No stack traces, exception text, SQL or paths in responses.** Return a generic message with a correlation id. Debug and trace modes are off in production.
- ⭐ **Fail closed:** an exception in a security path denies.
- **Catch narrowly; never swallow** errors around security-relevant work.
- **Log security events** (auth success and failure, authz failures, validation failures, session anomalies) with who, what, when and where. Neutralise CR, LF and delimiters to prevent log injection.
- **Keep PII and secrets out of logs:** allowlist the fields you log. Logs aren't web-served, and their volume is bounded.
- **Input the UI can never produce** means tampering: record it and count it per user or IP.

### Files, paths, redirects, outbound requests

- ⭐ **Paths:** never build a filesystem path from request data without canonicalizing it and confining it to a base directory. Generate names server-side, and check zip entries (zip-slip).
- **Uploads:**
  - authenticated, rate-limited and size-capped;
  - type checked by content, not by name or Content-Type;
  - stored outside the web root, or on a separate origin with `nosniff` and attachment disposition;
  - never executed.
- **Redirect targets** are allowlisted or relative-only. Reject `//host`, `\\` and `javascript:`.
- **SSRF:** server-side fetches of user-supplied URLs (webhooks, avatars, imports) allowlist hosts, block private and link-local ranges after DNS resolution, disable redirects, and set short timeouts. *(current practice)*
- **User-supplied content stays untrusted when read back:** filenames, EXIF data, and CSV cells starting with `= + - @` (formula injection).

### Races, resources, components

- ⭐ **TOCTOU on security decisions:** balances, quotas, coupons, one-time tokens, file existence. Use atomic conditional updates, constraints or locks (see failure-modes.md).
- **Bound cheap-to-call paths:** cap the size, time and page count of unauthenticated or expensive operations.
- **Native code:** bounds-checked copies, no `strcpy`, `sprintf` or `gets`, and offset and length overflow checks.
- **Dependencies:** no known CVEs, versions locked, not a duplicate of an existing library, not a huge library pulled in for one function.
- **Production config fails closed:** no debug mode, default credentials, test routes, directory listing or verbose banners. Framework security middleware (auth filters, CSRF, HTTPS-only) stays wired through refactors.

## 3. Severity

Severity = exploitability × impact.

- **Exploitability goes up** with: unauthenticated, remote, no user interaction, reliable, automatable.
- **Impact goes up** with: code execution, auth bypass, cross-tenant access, mass PII or credential exposure, money or inventory integrity.

| Typical severity | Examples |
|---|---|
| critical / high | RCE, SQL injection, auth bypass, IDOR on sensitive objects, hardcoded production secrets |
| high / medium | Stored XSS, CSRF on a sensitive action, an open redirect in an auth flow, no rate limit on login or reset |
| medium / low | Verbose errors, missing headers, missing hardening |

A finding is **real** only if you can:
1. name the attacker-controlled source;
2. show it reaches the sink without an effective control;
3. say what the attacker gains.

State the assumed attacker: anonymous, a user of tenant A, or an insider. If the value is a constant, server-generated, enum-validated or only admin-settable, downgrade or drop the finding.

## 4. Avoiding false positives

- Parameterized queries, constant strings, and identifiers from a fixed allowlist are safe.
- Framework auto-escaping is safe. Flag only the escape hatches and wrong-context uses.
- Bearer-token APIs without cookies don't need CSRF tokens.
- MD5 or SHA-1 for non-security uses (cache keys, ETags, checksums) is fine. So is `Math.random` for non-secret values (jitter, shuffles).
- Ownership checks may live in middleware, a policy layer, a repository or row-level security. Trace the whole path before reporting "missing check".
- Random UUIDs reduce guessability but are not authorization. Sequential ids are fine when ownership is enforced.
- Buffer-overflow rules apply only to native or `unsafe` code.
