#!/bin/sh
set -eu
exec python engine/serve.py --host 0.0.0.0 --port "${PORT:-8080}"
