# myADNU Larper (`col_lab4`)

Academic Management System built with Ruby on Rails 8 and MySQL (Docker Compose).

### Requirements
* **Docker** and **Docker Compose** (Docker Desktop on Windows/macOS, or Docker Engine + Compose plugin on Linux)
* **Git** (to clone the repository)
* **Available ports:** `3001` (web app) and `3307` (MySQL container)
* **Internet access:** Required on first `docker compose build`, and in the browser for Google Fonts (`Space Grotesk`), Bootstrap CDN, and the Naga City weather widget
* *(Everything else — Ruby `4.0.1`, Rails `8.1`, Bundler, Node.js, and MySQL `8.0` — runs inside the Docker containers automatically.)*

### How to Run

Clone the repository and enter the project directory first, then run:

BEFORE EVERYTHING, RUN `docker compose down` (to clear any previous containers using the ports in `docker-compose.yml` and avoid build conflicts)

FIRST, run `docker compose build` (only needed on first setup or when `Gemfile`/`Dockerfile` changes)

SECOND, start the database: `docker compose up -d db` (`web` automatically waits for MySQL to become healthy via the Compose healthcheck)

THIRD, run `docker compose run --rm web bundle exec rails db:migrate` (applies migrations and automatically creates default admin, staff, and student accounts without needing `seeds.rb`)

FOURTH (optional), run `docker compose run --rm web bundle exec rails db:seed` (only needed if you want to populate sample departments, teachers, subjects, sections, and 40 students)

FIFTH, run `docker compose up` and open **`http://localhost:3001`** in your browser.

*(If the containers are already running via `docker compose up -d`, you can apply new migrations anytime with `docker compose exec web bundle exec rails db:migrate`.)*

### Default Accounts (available automatically without running `db:seed`)
* **Admin:** `admin@myadnu.local` / `Admin12345!`
* **Staff:** `staff@myadnu.local` / `Staff12345!`
* **Student:** `student@myadnu.local` / `Student12345!`
* Any student created via the UI, seeded, or imported via CSV automatically receives `<initials><lastname>@myadnu.local` / `Student12345!`.

### Role Overview
* **Admin:** Full access to Departments, Teachers (including salary), Subjects, Sections (capacity & lab assignment), Students (including tuition & CSV import/export), Class Lists, Grades, Reports & Analytics, User Management, and Audit Activity Logs.
* **Staff:** Operations dashboard, Student/Section enrollment & bulk enrollment, section transfers, batch grade entry, printable Attendance Sheets, Campus Room & Lab Schedules, and non-financial exports (tuition fees and teacher salaries are hidden).
* **Student:** Scoped Student Portal with Today's Classes, Weekly Timetable, `.ics` Calendar Export, My Instructors, Itemized Tuition Breakdown, Grades & GPA standing, Printable COR & Grade Report, and self-service Password Change.
