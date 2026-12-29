# bookstore-frontend

The Bookstore web UI: a React single-page app (Vite, Tailwind) for listing, creating, editing and deleting books through the `bookstore-backend` API. In production it is a static site served by nginx.

![The list of books, with buttons to add, view, edit and delete a book](docs/images/book-list.jpg)

Part of the **Bookstore** project (with `bookstore-backend`), owned by `bookstore-team`. CI files under `.github/` are owned by `platform-team` (see `.github/CODEOWNERS`).

## Run locally

Start the API first (in `bookstore-backend`: `docker compose up`), then:

```bash
npm install
npm run dev      # http://localhost:5173, calls the API at http://localhost:8000
```

To try the production image:

```bash
docker build --build-arg APP_VERSION=1.2.3 -t bookstore-frontend:local .
docker run --rm -p 8080:8080 bookstore-frontend:local
```

The image calls the API on its own origin (`/api/books`), so on its own it shows an error until something routes `/api` to the backend, as the cluster gateway does.

## How the API URL works

The app reads `VITE_API_BACKEND_URL` at build time; Vite inlines it into the JavaScript bundle, so it cannot be changed when the container starts. Instead of building a different image per environment, the value comes from Vite's per-mode env files, both committed:

| File | Used by | Value | Result |
|---|---|---|---|
| `.env.development` | `npm run dev` | `http://localhost:8000` | Calls the local API on another port (the API allows CORS) |
| `.env.production` | `npm run build`, so every image | empty | Calls `/api/books` on the same origin; the cluster gateway sends `/api` to the backend and everything else to this app |

One image therefore runs unchanged in dev, staging and prod: build once, promote the same digest. For a private override, use `.env.development.local` (gitignored).

## Configuration

| Build arg | Default | Meaning |
|---|---|---|
| `APP_VERSION` | `dev` | Version shown in the header: `X.Y.Z` for a release, `main-<short sha>` for a main build. Set by CI. |

There is no runtime configuration.

## Build and release

CI is defined in `.github/workflows/ci.yml` and runs the org's shared pipelines from `atkaridarshan-org/ci-workflows`:

- Pull request: `npm ci`, `npm run lint` (zero warnings allowed), `npm run build`, and an image build that fails on a [critical vulnerability with a fix](https://github.com/atkaridarshan-org/ci-workflows#when-a-vulnerability-blocks-a-build).
- Merge to `main`: the image is published to Amazon ECR as `bookstore-frontend:main-<short sha>`, which the dev environment follows automatically.
- Tag `vX.Y.Z`: the image is built for amd64 and arm64, pushed to Amazon ECR, scanned and signed with cosign, with a signed SBOM and build provenance. A critical vulnerability with a fix stops the release. Last, it is tagged `bookstore-frontend:X.Y.Z`.

To release:

```bash
git tag v1.2.3 && git push origin v1.2.3
```

What each version changed is under [Releases](https://github.com/atkaridarshan-org/bookstore-frontend/releases), which CI creates after the image is published, from the titles of the merged pull requests.

Deployment is handled in `platform-gitops`:

- **Staging:** Kargo deploys a new release by itself.
- **Prod:** Kargo then opens a pull request there. Merging it deploys the same image.
- **Roll back:** first stop Kargo from moving forward again, then revert that commit, as described under [Common tasks](https://github.com/atkaridarshan-org/platform-gitops#common-tasks).

## How the image is built

- Stage 1 (`node:24-alpine`) runs `npm ci` and `npm run build` with `VITE_APP_VERSION` set from `APP_VERSION`.
- Stage 2 is the official `nginx` image, set up to run as uid 101 and listen on 8080, so the pod needs no root and no privileged port, as the cluster's Pod Security and Kyverno rules require. Only `dist/` and `nginx.conf` are copied in.
- `nginx.conf` sends unknown paths to `index.html`, so reloading a deep link such as `/books/details/<id>` works, and sets caching: hashed files in `/assets/` are cached for a year, `index.html` never.
- `nginx.conf` also answers `/healthz` for health checks and writes request logs in the [org's log format](https://github.com/atkaridarshan-org/.github/blob/main/docs/logging.md).

## In the developer portal

`catalog-info.yaml` registers this repo in Backstage: this component, which consumes the `bookstore-api` that `bookstore-backend` provides.

The component's name must stay equal to the Helm release name in `platform-gitops`, because the portal finds pods by the label the chart derives from it. `mkdocs.yml` and `docs/` become the Docs tab.

## Known gaps

- There are no automated tests yet; CI runs the linter and a production build.
