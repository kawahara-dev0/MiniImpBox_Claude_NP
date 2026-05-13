FROM ruby:3.3.11-slim

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
      build-essential libpq-dev libyaml-dev curl && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install gems into the bundle_cache volume; source code is provided at runtime by volume mount.
COPY Gemfile ./
RUN bundle install

EXPOSE 3000
# Build Tailwind CSS then start the server.
# tailwindcss:build writes app/assets/builds/tailwind.css into the mounted source directory.
CMD ["sh", "-c", "rm -f tmp/pids/server.pid && bundle exec rails tailwindcss:build && bundle exec rails server -b 0.0.0.0"]
