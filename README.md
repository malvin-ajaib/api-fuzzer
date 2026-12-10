# API Fuzzer

Fuzz REST APIs from their OpenAPI spec with [CATS](https://github.com/Endava/cats). No test code to write or maintain.

Run every command from the repo root.

## Quick start

```bash
./setup.sh                      # install the CATS binary into bin/
cp .env.example .env            # fill in the test-account email, password and PIN
./run.sh -t -h -d stg stock-regular --fuzzers=HappyPath
open cats-report/index.html
```

`setup.sh` installs CATS 15.6.0 by default. Use another version with `CATS_VERSION=x.y.z ./setup.sh`.

## Running against a collection

```bash
./run.sh [-h] [-d] [-r] <ENV> <service> [additional cats arguments]
```

| Flag | What it does |
|---|---|
| `-h` | Send `collections/<ENV>/<service>/headers.yaml` |
| `-d` | Use `collections/<ENV>/<service>/reference_data.yaml` |
| `-r` | Re-download the stored spec (`contract_file`) from `url` + `openapi_path`; if that fails, the stored copy is kept |
| `-t` | Log in with `get_token.py` first, then let CATS refresh the token every `AUTH_REFRESH_SECONDS` (default 300) |
| `-n` | Negative tests only: skip fuzzers that send valid data and expect 2XX (HappyPath, OnlyRequiredFields, ExamplesFields, …) |

These files in the service folder are applied automatically when they exist (comma- or newline-separated, `#` comments allowed):

- `paths.txt` limits fuzzing to the listed paths
- `skipPaths.txt` excludes paths
- `skipFuzzers.txt` lists fuzzers this service never runs (e.g. `OnlyRequiredFields`); it adds to `-n` and `--skipFuzzers`

Any other CATS argument is passed through, for example `--profile=quick`, `--blackbox`, `--dryRun` or `--maxRequestsPerMinute=300`.

### Adding a service

Services live in `collections/<ENV>/<service>/`. Create a `path.json` with `url` (the base URL the spec's paths are relative to) and `openapi_path`. Always check that the `url` host matches the environment folder, so you never fuzz production by mistake.

If the spec is served from a different host than the one requests go to (for example, requests go through a gateway), set `openapi_host` in `path.json`; `-r` and spec downloads use it instead of `url`.

To store the spec with the collection (for example when the run machine can't reach the docs URL), add `"contract_file": "openapi.json"` to `path.json` and put the file next to it. `run.sh` then uses the stored file and downloads nothing unless you pass `-r`.

Header and reference-data values starting with `$$` are read from environment variables or `.env` (gitignored). CATS only substitutes whole values, so a header like `Authorization` must hold the full value, including any `jwt ` or `Bearer ` prefix.

### Login and token refresh

Access tokens expire after about 15 minutes, so long runs used to fail halfway with `401 Your session has expired`. With `-t`:

1. `get_token.py` logs in the same way as qa-test-automation: `POST /api/v8/login/` → `POST /api/v4/users/me/pin/validate` → `GET /api/v3/users/me/`, using `EMAIL`, `PASSWORD` and `PIN` from `.env`. It writes `STOCK_AUTH` and `STOCK_USER_ID` to `.env` and caches tokens in `tmp/auth_tokens.json`.
2. CATS calls `auth_refresh.sh` every `AUTH_REFRESH_SECONDS` and puts the result in every header whose value is `auth_script`. The script reuses the cached token, refreshes it with `POST /api/v7/refresh/` when it would expire before the next call (less than `AUTH_REFRESH_SECONDS` + 2 minutes left), and logs in again if refreshing fails.

Log in to the same gateway that `path.json` sends requests to (`AUTH_BASE_URL`, Android by default), and keep `STOCK_DEVICE_SIGNATURE` the same for login and fuzzing. Refresh messages go to `tmp/auth_refresh.log`.

You can also run `python3 get_token.py` on its own to put a fresh token in `.env`.

Old collections are kept in `collections/stg/archive/` and still run as `./run.sh stg archive/<service>`.

## Profiles

Instead of picking fuzzers one by one, use a built-in profile:

| Profile | Focus |
|---|---|
| `health-check` | Happy path only |
| `quick` | Core smoke test: missing fields, wrong types, boundaries, SQLi, auth bypass |
| `crash` | Inputs aimed at 5xx errors; pairs well with `--blackbox` |
| `security` | Injection, IDOR, mass assignment, header attacks |
| `compliance` | OWASP API Security Top 10 |
| `ci`, `coverage`, `type-coercion` | Balanced CI suite, coverage, type-coercion bugs |
| `full` | Everything (default) |

```bash
./run.sh -h -d stg stock-regular --profile=quick
```

List all fuzzers with `./bin/cats list --fuzzers` and all profiles with `./bin/cats list --profiles`.

To test only the request body and query parameters (no header or HTTP-level tests), add `--checkFields`. It works with profiles too:

```bash
./run.sh -h -d stg stock-regular --profile=quick --checkFields
```

`--checkHeaders` and `--checkHttp` do the same for the other two categories.

Combine with `-n` for negative body tests only:

```bash
./run.sh -h -d -n stg stock-regular --profile=quick --checkFields
```

## Running without a collection

Pass the full OpenAPI URL. The server is worked out from it (an `/api/` prefix is kept). Jenkins uses this script.

```bash
./run_collectionless.sh http://my-svc.stg.ajaib.int/api/v3/api-docs --blackbox
```

## Running the security fuzzer

Runs the custom payloads in `fuzzers/security/` and takes the same flags as `run.sh`. `paths.txt`, `skipPaths.txt` and `skipFuzzers.txt` are not applied here because `cats run` doesn't support them.

```bash
./run_security.sh -h stg stock-regular
```

Since CATS 13.5, injection fuzzers for SQL, NoSQL and similar payloads are built in and run by default (see the `security` profile). The custom fuzzer is still useful for your own payload list.

## Reports

Results are written to `cats-report/`:

```bash
open cats-report/index.html
```

To export the summary to Excel:

```bash
pip install -r requirement.txt
```

```bash
python3 converter.py [cats-report/cats-summary-report.json] [summary.xlsx]
```

`report_upload.sh` uploads the report to GCS when `gcloud` is authenticated.

## Upgrade notes (13.3.2 → 15.x)

- TLS certificate and hostname checks are on by default. Add `--insecure` for HTTPS hosts with self-signed certificates.
- CATS reads a `.env` file by default and redacts secrets in reports.
- Security fuzzer files use the `steps:` + `fuzz:` format. The old `all:` / `targetFieldTypes` / `stringsFile` format runs 0 tests on 15.x and is removed in 16.0. `fuzzers/security/default.yml` has already been migrated.

For additional CATS arguments, see the official documentation: https://endava.github.io/cats/docs/commands-and-arguments/arguments

## Notes

No sensitive information in the collection files. Only put publicly available or local contracts here.
