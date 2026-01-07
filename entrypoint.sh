#!/bin/bash
set -e

# Start Apache in background
apache2-foreground &

# Wait for Apache to be ready
echo "Waiting for Apache to start..."
until curl -s http://localhost/bWAPP/install.php > /dev/null; do
  sleep 1
done

# Trigger installation
echo "Triggering installation..."
# We loop until we get a success message or the "already exists" message
# But since install.php returns 200 OK in both cases, we just need to ensure it runs.
# However, if the DB is not ready, install.php might fail (die).
# So we should check the output or exit code.
# Since install.php dies on connection error, curl might still return 200 if PHP handles the error gracefully (outputting text).
# But we can just retry a few times.

MAX_RETRIES=30
count=0
while [ $count -lt $MAX_RETRIES ]; do
    if curl -s "http://localhost/bWAPP/install.php?install=yes" | grep -q -E "installed successfully|already exists"; then
        echo "Installation check passed."
        break
    fi
    echo "Waiting for database connection... ($count/$MAX_RETRIES)"
    sleep 2
    count=$((count+1))
done

if [ $count -eq $MAX_RETRIES ]; then
    echo "Timeout waiting for installation."
fi

# Keep container running (wait for Apache)
wait
