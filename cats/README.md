# @api-fuzzer/CATS

CATS helps you perform fuzzy property-based testing against REST APIs without maintenance on the testing framework.

## Getting Started

To install dependencies:

```bash
./setup.sh
```

To run:

```bash
./run.sh <service_name> [additional cats arguments]
```

You can find the list of available services in the `collections` directory, if yours didn't exists yet, kindly add it according to the existing format, the mandatory fields are `url` and `openapi_path`.

For additional CATS arguments, kindly refer to the official documentation: https://endava.github.io/cats/docs/commands-and-arguments/arguments


## Running security fuzzer

After running the setup and the fuzzer, change the run script into:

```bash
./bin/cats run ./fuzzers/security/default.yml --contract="$CONTRACT_FILE" --server="$HOST" "$@"
```

## Notes
No sensitive informations on the collections files. Only put publicly available / local contracts here