# bookstore-frontend

The Bookstore web UI: a React single-page app, served by nginx. Owned by `bookstore-team`.

## Where it fits

```text
browser -> shared gateway -> /     -> bookstore-frontend
                          -> /api  -> bookstore-backend -> MongoDB
```

The app calls the API at `/api/books` on its own hostname. The gateway decides which service answers, so one image runs unchanged in every environment.

## How it behaves

- nginx sends unknown paths to `index.html`, so reloading a deep link such as `/books/details/<id>` works. The API lives under `/api`, so pages and API calls never share a path.
- The header shows the running version, which CI sets from the release tag.

When something is broken, follow the [Bookstore runbook](https://github.com/atkaridarshan-org/bookstore-backend/blob/main/docs/runbook.md).

Running, configuring and releasing the app are covered in the [README](https://github.com/atkaridarshan-org/bookstore-frontend#readme).
