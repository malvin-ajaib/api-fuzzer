# API Fuzzer
```
example:
./run.sh stg cfd-trading

example to run with custom header, custom query param/request body and limited paths
./run.sh stg cfd-trading --paths="/v1/cfd-trading/orders" --refData=collections/stg/cfd-trading/reference_data.yaml --headers=collections/stg/cfd-trading/headers.yaml
```
# IMPORTANT PARAMETER
```
--paths -> only run listed path [path1, path2]
--skipPaths -> to skip some path [path1, path2]
--refData -> file yaml contain data for request [filepath.yaml]
--headers -> file yaml contain header for request [filepath.yaml]
```

## @api-fuzzer/cats

Fuzz your Rest APIs codelessly as long as you have the OpenAPI Specifications

## @api-fuzzer/fast-check

To complement the fuzzer with more coverage and api protocols, use `fast-check`