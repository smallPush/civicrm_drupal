#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
test_dir=$(mktemp -d)
trap 'rm -rf -- "$test_dir"' EXIT
mkdir -p "$test_dir/bin" "$test_dir/files"
sed "s|/var/www/html/web/sites/default/files|$test_dir/files|" "$repo_dir/docker-entrypoint.sh" > "$test_dir/entrypoint.sh"

cat > "$test_dir/bin/runuser" <<'STUB'
#!/usr/bin/env bash
shift 4
if [[ $1 == --uri=* ]]; then
  shift
fi
printf '%s\n' "$1" >> "$TEST_CALLS"
case $1 in
  status)
    printf '%s\n' "$TEST_BOOTSTRAP"
    exit "$TEST_STATUS_EXIT"
    ;;
  sql:query)
    [[ $2 == *information_schema.tables* && $2 != *table_name* ]] || exit 90
    printf '%s\n' "$TEST_OBJECTS"
    exit "$TEST_SQL_EXIT"
    ;;
  site:install)
    [[ " $* " == *" --account-pass=$ADMIN_PASSWORD "* && ${#ADMIN_PASSWORD} -ge 16 ]] || exit 91
    ;;
esac
STUB

cat > "$test_dir/bin/no-op" <<'STUB'
#!/usr/bin/env bash
exit 0
STUB
for command in chown chmod mariadb-admin; do
  ln -s no-op "$test_dir/bin/$command"
done
cat > "$test_dir/bin/serve-fixture" <<'STUB'
#!/usr/bin/env bash
[[ ! -v ADMIN_PASSWORD ]]
STUB
chmod +x "$test_dir/bin/runuser" "$test_dir/bin/no-op" "$test_dir/bin/serve-fixture"

export PATH="$test_dir/bin:$PATH"
export TEST_CALLS="$test_dir/calls"
export DB_HOST=fixture DB_USER=fixture DB_PASSWORD=fixture DB_NAME=fixture
export TEST_BOOTSTRAP='' TEST_STATUS_EXIT=0 TEST_OBJECTS=0 TEST_SQL_EXIT=0
export DRUPAL_AUTO_INSTALL=1 ADMIN_PASSWORD=fixture-administrator-password

check_case() {
  local name=$1 expected_status=$2 expected_installs=$3
  shift 3
  local status=0 installs
  : > "$TEST_CALLS"
  env "$@" bash "$test_dir/entrypoint.sh" serve-fixture > "$test_dir/output" 2>&1 || status=$?
  installs=$(awk '/^site:install$/ { count++ } END { print count+0 }' "$TEST_CALLS")
  if [[ $status != "$expected_status" || $installs != "$expected_installs" ]]; then
    printf 'FAIL %s (status %s, installations %s)\n' "$name" "$status" "$installs" >&2
    cat "$test_dir/output" >&2
    exit 1
  fi
  printf 'PASS %s\n' "$name"
}

check_case 'existing site needs no installation settings' 0 0 TEST_BOOTSTRAP=Successful DRUPAL_AUTO_INSTALL=0 ADMIN_PASSWORD=
check_case 'existing site ignores installation opt-in' 0 0 TEST_BOOTSTRAP=Successful
check_case 'failed bootstrap status cannot pass as installed' 1 0 TEST_BOOTSTRAP=Successful TEST_STATUS_EXIT=1 DRUPAL_AUTO_INSTALL=0
check_case 'installation requires opt-in' 1 0 DRUPAL_AUTO_INSTALL=0
check_case 'installation requires password' 1 0 ADMIN_PASSWORD=
check_case 'known weak default is rejected' 1 0 ADMIN_PASSWORD=admin
check_case 'whitespace password is rejected' 1 0 'ADMIN_PASSWORD=                  '
check_case 'nonempty database is protected' 1 0 TEST_OBJECTS=1
check_case 'unconfirmed database is protected' 1 0 TEST_OBJECTS=
check_case 'failed query with zero output is protected' 1 0 TEST_SQL_EXIT=1
check_case 'explicit install in confirmed empty database' 0 1

exec {test_lock}<"$test_dir/files"
flock -xn "$test_lock"
check_case 'second installer sharing the files volume is stopped' 1 0
exec {test_lock}<&-
