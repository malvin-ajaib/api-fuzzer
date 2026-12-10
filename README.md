# @api-fuzzer/CATS

CATS helps you perform fuzzy property-based testing against REST APIs without maintenance on the testing framework.

## Getting Started

Install the CATS binary into `bin/` (defaults to 15.6.0; override with `CATS_VERSION`):

```bash
./setup.sh
```

```bash
CATS_VERSION=15.6.0 ./setup.sh
```

## Running against a collection

```bash
./run.sh [-h] [-d] <ENV> <service> [additional cats arguments]
```

Example:

```bash
./run.sh -h -d stg cfd-trading --blackbox
```

- `-h` sends `collections/<ENV>/<service>/headers.yaml`
- `-d` uses `collections/<ENV>/<service>/reference_data.yaml`
- `collections/<ENV>/<service>/skipPaths.txt` is applied automatically when it exists (comma- or newline-separated, `#` comments allowed)

Services live in `collections/<ENV>/<service>/`. To add one, create a `path.json` with the mandatory fields `url` and `openapi_path`. Always check that the `url` host matches the environment folder, so you never fuzz production by mistake.

## Running without a collection

Pass the full OpenAPI URL. The server is worked out from it (an `/api/` prefix is kept). Jenkins uses this script.

```bash
./run_collectionless.sh http://my-svc.stg.ajaib.int/api/v3/api-docs --blackbox
```

## Running the security fuzzer

Runs the custom payloads in `fuzzers/security/` and takes the same flags as `run.sh`. `skipPaths.txt` is not applied here because `cats run` doesn't support `--skipPaths`.

```bash
./run_security.sh -h stg cfd-trading
```

Since CATS 13.5, injection fuzzers for SQL, NoSQL and similar payloads are built in and run by default. The custom fuzzer is still useful for your own payload list.

## Reports

Results are written to `cats-report/`. Open `cats-report/index.html` for the summary. To export the summary to Excel:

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

For additional CATS arguments, refer to the official documentation: https://endava.github.io/cats/docs/commands-and-arguments/arguments

## Notes
No sensitive information in the collection files. Only put publicly available or local contracts here.
