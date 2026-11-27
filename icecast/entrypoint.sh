#!/bin/sh
# Render icecast.xml from the mounted template, substituting the
# credentials from the environment, then run Icecast on the result.
#
# index()/substr() based substitution is used instead of sed/awk gsub
# so that any password (/, &, |, \) is handled safely.
set -eu

awk -v src="$ICECAST_SOURCE_PASSWORD" -v adm="$ICECAST_ADMIN_PASSWORD" \
  -v relay="$ICECAST_RELAY_PASSWORD" '
{
  while ((i = index($0, "@SOURCE_PASSWORD@")) > 0)
    $0 = substr($0, 1, i - 1) src substr($0, i + 17)
  while ((i = index($0, "@ADMIN_PASSWORD@")) > 0)
    $0 = substr($0, 1, i - 1) adm substr($0, i + 16)
  while ((i = index($0, "@RELAY_PASSWORD@")) > 0)
    $0 = substr($0, 1, i - 1) relay substr($0, i + 16)
  print
}' /etc/icecast.xml > /tmp/icecast.xml

exec icecast -c /tmp/icecast.xml
