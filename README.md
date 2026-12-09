# myADNU Larper (`col_lab4`)

Academic Management System built with Ruby on Rails 8 and MySQL (Docker Compose).

### Requirements

- **Docker** and **Docker Compose** (Docker Desktop on Windows/macOS, or Docker Engine + Compose plugin on Linux)
- **Git** (to clone the repository — or download the ZIP from GitHub)
- **Available ports:** `3001` (web app) and `3307` (MySQL container)
- **Internet access:** Required on first `docker compose build`, and in the browser for Google Fonts (`Space Grotesk`), Bootstrap CDN, and the Naga City weather widget
- _(Everything else — Ruby `4.0.1`, Rails `8.1`, Bundler, Node.js, and MySQL `8.0` — runs inside the Docker containers automatically.)_

### Installing Docker

#### Windows (10 / 11)

1. **Enable WSL 2** (if not already installed) — open PowerShell as Administrator and run:
   ```powershell
   wsl --install
   ```
   Restart your computer if prompted.
2. **Install Docker Desktop** — download from [docker.com/products/docker-desktop](https://www.docker.com/products/docker-desktop/) (or run `winget install Docker.DockerDesktop` in PowerShell). Keep **Use WSL 2 instead of Hyper-V** enabled during setup and restart if prompted.
3. **Start Docker Desktop** and wait until the bottom status bar shows **Engine running** (keep it running while using the app).
4. **Verify** in PowerShell or Command Prompt:
   ```powershell
   docker --version
   docker compose version
   ```
5. _(Optional)_ Install Git from [git-scm.com/download/win](https://git-scm.com/download/win) (or `winget install Git.Git`) if you plan to clone with `git clone`.

### Troubleshooting (Windows / Docker Desktop)

#### `docker : The term 'docker' is not recognized...` in PowerShell

If Docker Desktop is installed (`C:\Program Files\Docker\Docker\resources\bin\docker.exe`) but PowerShell does not recognize `docker`:

1. **Close and reopen** your terminal / IDE (or restart Windows if Docker Desktop just finished installing) so PowerShell reloads `PATH`.
2. Or refresh `PATH` immediately in the current PowerShell session:
   ```powershell
   $env:Path += ";C:\Program Files\Docker\Docker\resources\bin"
   ```
3. If a brand-new PowerShell window still does not recognize `docker`, add it permanently to your user `PATH` and open a new terminal:
   ```powershell
   [Environment]::SetEnvironmentVariable("Path", [Environment]::GetEnvironmentVariable("Path", "User") + ";C:\Program Files\Docker\Docker\resources\bin", "User")
   ```
4. Make sure **Docker Desktop** is open and its status bar shows **Engine running**, then verify with `docker --version` and `docker compose version`.

#### `docker compose build` fails with `lookup production.cloudfront.docker.com: no such host`

This is a DNS / network drop inside Docker Desktop (WSL 2) while pulling the `ruby:4.0.1` base image, not an error in the `Dockerfile`:

1. Pre-pull the base image and retry the build (Docker reuses already-downloaded layers):
   ```powershell
   docker pull ruby:4.0.1
   docker compose build
   ```
2. If it still fails with `no such host`:
   - Check your internet connection and temporarily disconnect any VPN.
   - Reset WSL 2 networking: quit **Docker Desktop** from the system tray, run `wsl --shutdown` in PowerShell, reopen **Docker Desktop** until **Engine running**, and retry `docker compose build`.
   - If DNS continues to fail, open Docker Desktop → **Settings** → **Docker Engine**, add `"dns": ["8.8.8.8", "1.1.1.1"]` to the JSON config, and click **Apply & restart**.

#### Linux (Ubuntu)

Install Docker Engine and the Docker Compose v2 plugin from Docker's official `apt` repository:

```bash
# 1. Install prerequisites and add Docker's official GPG key
sudo apt-get update
sudo apt-get install -y ca-certificates curl git
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# 2. Add the Docker apt repository
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# 3. Install Docker Engine and the Compose plugin
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker

# 4. Allow running docker without sudo (apply in current shell or log out/in)
sudo usermod -aG docker "$USER"
newgrp docker

# 5. Verify installation
docker --version
docker compose version
```

### How to Run

Clone the repository and enter the project directory first:

```bash
git clone https://github.com/l-bit-1/col_lab4.git
cd col_lab4
```

Then run:

BEFORE EVERYTHING, RUN `docker compose down` (to clear any previous containers using the ports in `docker-compose.yml` and avoid build conflicts)

FIRST, run `docker compose build` (only needed on first setup or when `Gemfile`/`Dockerfile` changes)

SECOND, start the database: `docker compose up -d db` (`web` automatically waits for MySQL to become healthy via the Compose healthcheck)

THIRD, run `docker compose run --rm web bundle exec rails db:migrate` (applies migrations and automatically creates default admin, staff, and student accounts without needing `seeds.rb`)

FOURTH (optional), run `docker compose run --rm web bundle exec rails db:seed` (only needed if you want to populate sample departments, teachers, subjects, sections, and 40 students)

FIFTH, run `docker compose up` and open **`http://localhost:3001`** in your browser.

_(If the containers are already running via `docker compose up -d`, you can apply new migrations anytime with `docker compose exec web bundle exec rails db:migrate`.)_

### Default Accounts (available automatically without running `db:seed`)

- **Admin:** `admin@myadnu.local` / `Admin12345!`
- **Staff:** `staff@myadnu.local` / `Staff12345!`
- **Student:** `student@myadnu.local` / `Student12345!`
- Any student created via the UI, seeded, or imported via CSV automatically receives `<initials><lastname>@myadnu.local` / `Student12345!`.

### Role Overview

- **Admin:** Full access to Departments, Teachers (including salary), Subjects, Sections (capacity & lab assignment), Students (including tuition & CSV import/export), Class Lists, Grades, Reports & Analytics, User Management, and Audit Activity Logs.
- **Staff:** Operations dashboard, Student/Section enrollment & bulk enrollment, section transfers, batch grade entry, printable Attendance Sheets, Campus Room & Lab Schedules, and non-financial exports (tuition fees and teacher salaries are hidden).
- **Student:** Scoped Student Portal with Today's Classes, Weekly Timetable, `.ics` Calendar Export, My Instructors, Itemized Tuition Breakdown, Grades & GPA standing, Printable COR & Grade Report, and self-service Password Change.
