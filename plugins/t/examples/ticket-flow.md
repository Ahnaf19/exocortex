---
github: acme/shop
---
# Ticket profile: shop

## Repos
<!-- api and web are areas of one repo: a ticket's Repos has one row for it (path .), and one PR -->
| name | path | test |
|---|---|---|
| api | services/api | `make test` |
| web | web | `npm test` |

## Contracts
- `services/api/openapi.yaml`: the public API
- `services/api/migrations/`: the database schema

## Review checks
- A new endpoint is in openapi.yaml and checks auth.
- A migration can be rolled back, or the plan says why not.

## Validation
Bring-up: `docker compose up -d`
Checks: API scenarios with curl against `localhost:8080` (claude); UI scenarios in the browser (user)
Walkthrough: no

## Style
Commits: `type(scope): change`
Branch: `type/<id>-<slug>`
PR title: same as commits
Sign-off: the tech lead
Never: commit `.env` files
