#!/usr/bin/env bash
set -euo pipefail

# Usage: ./bandit.sh <level>
# Connects to the given OverTheWire Bandit level over SSH.

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <level>" >&2
  exit 1
fi

level="$1"

if [[ ! "$level" =~ ^[0-9]+$ ]]; then
  echo "Error: level must be a number, got '$level'" >&2
  exit 1
fi

user="bandit${level}"
ssh "${user}@bandit.labs.overthewire.org" -p 2220
