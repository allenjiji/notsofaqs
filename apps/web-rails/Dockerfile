FROM ruby:3.3
WORKDIR /app
RUN apt-get update -y && apt-get install -y build-essential libpq-dev nodejs
COPY Gemfile Gemfile.lock* /app/
RUN bundle install
COPY . /app
EXPOSE 3000
CMD ["bash","-lc","bin/rails s -b 0.0.0.0 -p ${PORT:-3000}"]
