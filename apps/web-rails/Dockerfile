FROM ruby:3.3
WORKDIR /app
RUN apt-get update -y && apt-get install -y build-essential libpq-dev nodejs npm
COPY Gemfile Gemfile.lock* /app/
RUN bundle install
COPY . /app

# Run Rails asset precompilation
RUN bundle exec rails assets:precompile

# Make build script executable and run it
RUN chmod +x ./build-frontend.sh && ./build-frontend.sh

EXPOSE 3000
CMD ["./start.sh"]
