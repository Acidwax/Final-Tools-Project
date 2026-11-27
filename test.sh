#!/usr/bin/env sh
# Tests that the test-client container can reach Nginx by name.
EXPECTED="Hello from Terraform and Nginx"

RESPONSE=$(docker exec test-client wget -qO- http://web) || {
  echo "FAIL: could not reach http://web from test-client"
  exit 1
}

case "$RESPONSE" in
  *"$EXPECTED"*)
    echo "PASS: Nginx returned the expected content"
    exit 0
    ;;
  *)
    echo "FAIL: unexpected response"
    exit 1
    ;;
esac
