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

[GitHub Actions CI runs](https://github.com/jianyue3079/3100project/actions/workflows/ci.yml) contain the model and acceptance test results. The combined SimpleCov report measures line and branch coverage across the Ruby files in `app/`. CI requires 80% line coverage and uploads the HTML report.

The collection acceptance scenario covers the path from a submitted claim to approval and pickup. The companion model tests exercise a pickup before approval and a second pickup after collection. The same transitions run in a database transaction, including the check that the claim has its expected status.

## Cloud deployment

Deployed URL: pending hosting account and database provisioning.

The root `render.yaml` defines a Docker web service. Connect this repository to Render, create a Blueprint from the repository, and enter the PostgreSQL connection string as `DATABASE_URL` in Render. Render generates `SECRET_KEY_BASE`. The container migrates and seeds the database at launch and serves traffic on the platform port. The health-check endpoint is `/up`. Use a database that stays available through grading, since Render's free managed PostgreSQL databases expire after 30 days.

## Known limitations

The course demo uses seeded accounts and text evidence. The service has no registration, account recovery, uploads, or notifications. Demo users share one database, so finishing a pickup consumes that listing for later sessions. Staff can create fresh synthetic listings for repeated demonstrations.

## Acknowledgements

OpenAI Codex assisted with application code, automated tests, CI and deployment configuration, and documentation. The implementation uses Rails, Puma, bcrypt, SQLite, PostgreSQL, RSpec, Cucumber, Capybara, and SimpleCov. The interface uses DM Sans and Instrument Serif.
