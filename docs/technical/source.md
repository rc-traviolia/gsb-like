# Price source

## Responsibility

Reads the text of a price list from a file or a URL.

## Location

- `src/source.js`

## Behavior

A source that starts with `http://` or `https://` is read with a GET request that retries on failure. A response status outside 200 to 299 gives the error `Cannot read <source>: HTTP <status>`.

Any other source is read as a UTF-8 file. A file that cannot be read gives the error `Cannot read <source>`.
