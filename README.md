# Campus Lost & Found

**CSCI 3100 Fall 2026 · Option B · Course demonstration**

Final membership: Li, Zinuo (solo). All data and demo accounts are fictional.

Campus Lost & Found lets members search available found items, submit ownership evidence, and check their claim status. A facility's staff can publish or edit listings, review claims, and record pickup.

## Workflow and rules

- Public search filters by item name, facility, and category. Available records expose the item name, facility, category, and found date.
- A valid claim reserves the item and takes it out of public search. Members see the status of their own claims. Only staff from that facility can read ownership evidence, claimant contact details, and staff descriptions.
- Same-facility staff can approve or reject a submitted claim. Approval holds the item until staff confirm pickup. Rejection reopens the listing for another claimant. A member gets one submission per item.
- The database and transactional transitions enforce one open or collected claim per item. Pickup requires prior approval. Invalid or duplicate transitions leave both records unchanged. Staff can only manage their own facility's records.

## Run locally

Use Ruby 3.3.14, Rails 8.0.5.2, Bundler 2.5.22, and SQLite 3 (via the sqlite3 gem). Production uses PostgreSQL. Rails runs on Puma.

```sh
bundle config set --local without production
bundle install
bundle exec ruby bin/rails db:prepare
bundle exec ruby bin/rails db:seed
bundle exec ruby bin/rails server
```

Open [localhost:3000](http://localhost:3000). Re-running the seed command leaves existing claims and item statuses intact.

| Role | Facility | Email |
| --- | --- | --- |
| Member | Can claim from either facility | `member@example.test` |
| Staff | University Library | `library@example.test` |
| Staff | University Sports Centre | `sports@example.test` |

All three accounts use the fictional demo password `CampusDemo2026!`.

## Automated tests and CI

```sh
RAILS_ENV=test bundle exec ruby bin/rails db:create db:migrate
bundle exec rspec
mkdir -p coverage-results/rspec coverage-results/cucumber
cp coverage/.resultset.json coverage-results/rspec/
bundle exec cucumber
cp coverage/.resultset.json coverage-results/cucumber/
bundle exec ruby script/coverage_report.rb
```

The shell commands above use Bash. For PowerShell, set `$env:RAILS_ENV = "test"` before creating and migrating the test database, create the two result folders with `New-Item -ItemType Directory -Force`, and copy each result with `Copy-Item`.

[CI runs for main](https://github.com/jianyue3079/3100project/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush) show the commit SHA and results for each push. The combined SimpleCov report measures line and branch coverage across the Ruby files in `app/`. CI requires 80% line coverage and uploads the HTML report. The [application verification run](https://github.com/jianyue3079/3100project/actions/runs/48359860514) for `a057db30c3fd` passed 9 model tests and 7 acceptance scenarios. Combined coverage was **93.79% line** and **79.17% branch**. CI also builds the Docker image and checks production startup, PostgreSQL migrations and demo seeding, the public homepage, and the stylesheet.

### TDD example for rejected claim retries

The rejection story allows a different claimant to submit after staff reject a claim. A regression spec retried the existing rejected claim and expected the listing to stay available. The [red CI run](https://github.com/jianyue3079/3100project/actions/runs/48359637176) reproduced the bug: submitting that record took the item out of circulation again. The fix checks that a submission is a new claim before touching the item. The existing acceptance scenario also checks that a rejection makes the item searchable again.

## Cloud deployment

Deployed URL: pending hosting account and database provisioning.

The root `render.yaml` defines a Docker web service. Provision PostgreSQL, connect this repository to Render, and create a Blueprint from the repository's `main` branch. Enter the PostgreSQL connection string as `DATABASE_URL` in the Blueprint setup. For a Render database in the same region, use its Internal Database URL. Render generates `SECRET_KEY_BASE`. The container migrates and seeds the database at launch and serves traffic on the platform port. The health-check endpoint is `/up`. Use a database that stays available through grading, since Render's free managed PostgreSQL databases expire after 30 days.

## Known limitations

The course demo uses seeded accounts and text evidence. The service has no registration, account recovery, uploads, or notifications. Demo users share one database, so finishing a pickup consumes that listing for later sessions. Staff can create fresh synthetic listings for repeated demonstrations.

## Acknowledgements

OpenAI Codex assisted with application code, automated tests, CI and deployment configuration, and documentation. The implementation uses Rails, Puma, bcrypt, SQLite, PostgreSQL, RSpec, Cucumber, Capybara, and SimpleCov. The interface uses DM Sans and Instrument Serif.
