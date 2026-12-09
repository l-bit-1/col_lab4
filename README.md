# README

This README would normally document whatever steps are necessary to get the
application up and running.

BEFORE EVERYTHING, RUN "docker compose down" (to use the port in our "docker-compose.yml" and to avoid conflicts in building the application)

FIRST, run "docker compose build" (only needed on first setup or when Gemfile/Dockerfile changes)
SECOND, run "docker compose run --rm web rails db:migrate" (applies migrations and automatically creates default admin, staff, and student accounts without needing seeds.rb)
THIRD (optional), run "docker compose run --rm web rails db:seed" (only needed if you want to populate sample departments, teachers, subjects, sections, and 40 students)
FOURTH, run "docker compose up"

### Default Accounts (available automatically without running `db:seed`)
* **Admin:** `admin@myadnu.local` / `Admin12345!`
* **Staff:** `staff@myadnu.local` / `Staff12345!`
* **Student:** `student@myadnu.local` / `Student12345!`
* Any student created via the UI or seeded automatically receives `<initials><lastname>@myadnu.local` / `Student12345!`.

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
