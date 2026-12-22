# bookstore-frontend

The Bookstore web UI: a React single-page app, served by nginx. Owned by `bookstore-team`.

## Where it fits

```text
browser -> shared gateway -> /       -> bookstore-frontend
                          -> /books  -> bookstore-backend -> MongoDB
```

The app calls the API at `/books` on its own hostname. The gateway decides which service answers, so one image runs unchanged in every environment.

## How it behaves

- nginx sends unknown paths to `index.html`, so the app handles its own routes.
- Known gap: the pages live under `/books/...` too, for example `/books/details/<id>`. Navigating inside the app works, but reloading such a page in the cluster sends the request to the backend, which answers 404.
- The header shows the running version, which CI sets from the release tag.

Running, configuring and releasing the app are covered in the [README](https://github.com/atkaridarshan-org/bookstore-frontend#readme).
