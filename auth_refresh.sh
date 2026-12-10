#!/bin/bash
# Called by CATS (--authRefreshScript) to get a fresh "jwt <token>" for headers set to auth_script.
# CATS reads stdout AND stderr into the header, so log messages go to tmp/auth_refresh.log instead.
cd "$(dirname "$0")" || exit 1
mkdir -p tmp
exec python3 get_token.py --print 2>>tmp/auth_refresh.log
