# graphql.fish

A 2017 serverless GraphQL demo: a fish API and a React app that shows the fish.

### API

`api/` is the 2017 [Apollo Launchpad](https://launchpad.graphql.com/nxxxpj9mx7) schema (`allFish`, `fish(index: Int)`) on a [graphql-yoga](https://the-guild.dev/graphql/yoga-server) server. It runs on Cloud Run and is served at [graphql.fish/api/graphql](https://graphql.fish/api/graphql), with GraphiQL at [/api/graphiql](https://graphql.fish/api/graphiql), through a Firebase Hosting rewrite.

```bash
cd api
npm ci --ignore-scripts
npm start             # PORT defaults to 4000
```

Then open http://localhost:4000/api/graphiql.

### Static sites

The source of the old [graphql.fish](https://graphql.fish) app and its [slides](http://slides.graphql.fish) was lost and recovered from the live sites' source maps. `original/` and `slides/` each hold the stock create-react-app template version, a lock file and two patches: `0001` is the 2017/2018 code, `0002` the 2026 changes.

```bash
./build.sh            # or: ./build.sh original
```

This writes `dist/original/` (served at `/`), `dist/slides/` (served at `/slides/`) and `dist/hosting/`, which combines both. To change a site, edit `<site>/app/` and regenerate its patch with `diff`. Don't regenerate the lock files: they are arranged by hand to match npm 5's layout.

### Deploying

Every push to `main` builds `api/` into an image and deploys it to the Cloud Run service `graphql-fish-api`, then builds the sites and deploys every Firebase Hosting target in `firebase.json` (site IDs in `.firebaserc`):

| Target | Site | Domain | Does |
| --- | --- | --- | --- |
| `main` | `dermah-graphql-fish` | graphql.fish | the app at `/`, the slides at `/slides/`, mx at `/mx/` |
| `slides` | `slides-graphql-fish` | slides.graphql.fish | redirects to `https://graphql.fish/slides/<path>` |
| `api` | `api-graphql-fish` | api.graphql.fish | proxies everything to the Cloud Run service `graphql-fish-api` (`europe-west1`) |

The `build` job runs `build.sh` with no access to GCP and hands `dist/hosting/` to the `deploy` job as an artifact. Only `deploy` can get a GCP token; it runs firebase-tools from the lock file in `deploy/`, installed with `npm ci --ignore-scripts`.

One-time setup, as a project owner:

```bash
cd terraform
export GOOGLE_OAUTH_ACCESS_TOKEN="$(gcloud auth print-access-token)"
terraform init -backend-config=bucket=<state bucket>
terraform apply
gh variable set GCP_WORKLOAD_IDENTITY_PROVIDER --body <workload identity provider resource name>
```
