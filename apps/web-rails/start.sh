#!/bin/bash
set -e

# Set default port if not provided
export PORT=${PORT:-3000}

# Run database migrations if needed
bundle exec rails db:prepare

# Start the Rails server
exec bundle exec rails server -b 0.0.0.0 -p $PORT
