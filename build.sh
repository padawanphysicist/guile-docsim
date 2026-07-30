#!/bin/sh
#
# Helper script to generate/update configuration files
#

set -e

autoreconf --verbose --install --force

./configure

make dist
