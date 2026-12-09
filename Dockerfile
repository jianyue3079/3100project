FROM ruby:3.3.14-slim

ENV RAILS_ENV=production BUNDLE_WITHOUT=development:test
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends build-essential libpq-dev libyaml-dev tzdata && rm -rf /var/lib/apt/lists/*
COPY Gemfile* ./
RUN bundle install
COPY . .
RUN groupadd --system app && useradd --system --gid app app && mkdir -p tmp/pids log && chown -R app:app tmp log
USER app
EXPOSE 3000
CMD ["sh", "script/start-production.sh"]
