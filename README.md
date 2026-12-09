# README

This README would normally document whatever steps are necessary to get the
application up and running.

BEFORE EVERYTHING, RUN "docker compose down" (to use the port in our "docker-compose.yml" and to avoid conflicts in building the application)

FIRST,run "docker compose build"
SECOND, run "docker compose run --rm web rails db:migrate" (to access the application without having to click "run pending migrations")
THIRD, run "docker compose run --rm web rails db:seed" (to create the default accounts and populate student count)

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...
# col_lab4
