# api.graphql.fish



This project was created with [Apollo Launchpad](https://launchpad.graphql.com)

You can see the original pad at [https://launchpad.graphql.com/nxxxpj9mx7](https://launchpad.graphql.com/nxxxpj9mx7)

### Quick start guide

```bash
yarn
yarn start
```
Then open `http://localhost:4000/graphiql` in your browser.



### Different versions

Check out the [different branches](https://github.com/Dermah/api.graphql.fish/branches) to see how the code differs between Express and Lambda.

### Static sites

The source of the old [graphql.fish](https://graphql.fish) app and its [slides](http://slides.graphql.fish) was lost and recovered from the live sites' source maps. `original/` and `slides/` each hold the stock create-react-app template version, a lock file and two patches: `0001` is the 2017/2018 code, `0002` the 2026 changes.

```bash
./build.sh            # or: ./build.sh original
```

This writes `dist/original/` (served at `/`), `dist/slides/` (served at `/slides/`) and `dist/hosting/`, which combines both. To change a site, edit `<site>/app/` and regenerate its patch with `diff`. Don't regenerate the lock files: they are arranged by hand to match npm 5's layout.

### Deploying

Every push to `main` builds the sites and deploys `dist/hosting/` to Firebase Hosting (https://dermah-graphql-fish.web.app/).

The `build` job runs `build.sh` with no access to GCP and hands `dist/hosting/` to the `deploy` job as an artifact. Only `deploy` can get a GCP token; it runs firebase-tools from the lock file in `deploy/`, installed with `npm ci --ignore-scripts`.

One-time setup, as a project owner:

```bash
cd terraform
export GOOGLE_OAUTH_ACCESS_TOKEN="$(gcloud auth print-access-token)"
terraform init -backend-config=bucket=<state bucket>
terraform apply
gh variable set GCP_WORKLOAD_IDENTITY_PROVIDER --body <workload identity provider resource name>
```
