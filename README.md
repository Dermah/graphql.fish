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

The source of the old [graphql.fish](https://graphql.fish) site (Create React App) and its [slides](http://slides.graphql.fish) (Spectacle) was lost, then recovered from the live sites' source maps. Each one is stored as patches on top of the stock template it was generated from:

- `original/`: the react-scripts 1.0.17 template, deps resolved as of 2017-12-15 (the versions in the live bundle; it was deployed 2018-01-28)
- `slides/`: the spectacle-scripts 2.0.0 template, deps resolved as of 2017-12-14

Each folder holds the `package.json` that create-react-app generated, the `package-lock.json`, `patches/0001-*.patch` (the 2017/2018 changes) and `patches/0002-*.patch` (2026 changes: original is built for `/` and links to `/slides/`, slides is built for `/slides`, no service-worker registration; the API stays at `https://api.graphql.fish/graphql` until it is ported). The slides images are in `slides/assets/`.

```bash
./build.sh            # or: ./build.sh original
```

For each site this copies `template/` from the pinned scripts package (checked against the lock file), applies the patches, runs `npm ci` and `npm run build`, and writes `dist/original/` and `dist/slides/`. For now `dist/original/` is deployed at the root of graphql.fish (it moves to `/original/` later) and `dist/slides/` at `/slides/`. The lock files mirror npm 5's layout (`promise`@8 and `core-js`@2 hoisted, older copies nested under `fbjs`) so the bundles match the live ones module for module. The generated app lives in `<site>/app/` (git-ignored); edit there and regenerate a patch with `diff`. `service-worker.js` at the repo root is a kill switch so browsers that still have the old service worker unregister it; build.sh deletes the unused CRA-generated worker from both sites and copies the kill switch to `dist/original/service-worker.js`, which is served at `/service-worker.js`.
