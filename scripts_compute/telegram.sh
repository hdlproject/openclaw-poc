#!/usr/bin/env bash
set -euo pipefail

oc pairing list telegram
oc pairing approve telegram <code>
