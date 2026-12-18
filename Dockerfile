FROM ruby:3.4-slim

RUN sed -i 's#http://deb.debian.org#https://deb.debian.org#g' /etc/apt/sources.list.d/debian.sources \
    && apt-get update \
    && apt-get install -y --no-install-recommends build-essential git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /srv/jekyll

# Build from a copy of the site's Gemfile plus webrick (needed by `jekyll serve`
# on Ruby 3), so the site's own Gemfile doesn't have to change for Docker.
COPY Gemfile /opt/docker-gemfile/Gemfile
RUN echo 'gem "webrick"' >> /opt/docker-gemfile/Gemfile
ENV BUNDLE_GEMFILE=/opt/docker-gemfile/Gemfile
RUN bundle install

COPY . .

EXPOSE 4000

# _scripts/build_checks.rb collapses the theme's Sass warnings into a summary line and checks links (see README.md).
CMD ["ruby", "_scripts/build_checks.rb", "bundle", "exec", "jekyll", "serve", "--host", "0.0.0.0", "--livereload", "--livereload-port", "35730", "--force_polling"]
