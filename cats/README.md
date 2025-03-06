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


## Notes
No sensitive informations on the collections files. Only put publicly available / local contracts here