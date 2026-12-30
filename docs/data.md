# The published data

[openheritage.uk/data](https://openheritage.uk/data) says what can be downloaded, how to use it and how to credit it. This page is for people who change what is published. Don't describe a file or a field here, so that nothing has to be kept right in two places.

## Where each thing is said

| What | Where to change it |
| --- | --- |
| What a field means | The `description` in its [schema](../schemas). The first sentence of each field of a place is shown on the page, so write that one for people who use the data |
| What a file holds | `FILES` in [pipeline/downloads.py](../pipeline/downloads.py) |
| Everything else on the page | [site/worker/data-page.js](../site/worker/data-page.js) |
| The addresses in [openapi.json](https://openheritage.uk/openapi.json) | `ADDRESSES` in [site/worker/openapi.js](../site/worker/openapi.js). What each one answers comes from its schema |
| Where the data came from | `datapackage.json`, which [the sources pages](https://openheritage.uk/sources) are made from |

Counts and examples on the page are made from the published files.

## Where the files are made

- **The list, the organisations and each place's files** come from [pipeline/downloads.py](../pipeline/downloads.py), and are sent by [publishing](publishing.md).
- **Answers for a nation, a county, an organisation, a tag, a search, and a place with no model** come from [site/worker/data.js](../site/worker/data.js).
- **The spreadsheet**, `/places.csv`, comes from [site/worker/csv.js](../site/worker/csv.js). A new field needs adding to its columns.

## Rules

- **Addresses don't change.** If a place gets a new id, its old one goes in `old_ids`.
- **Fields can be added**, but existing ones keep their names and meaning.
- **Every JSON answer starts with `$schema`** and follows a schema whose file name begins with `published-`. A new kind of answer needs one, a line in [tests/test_schemas.py](../tests/test_schemas.py), and one in [site/worker/openapi.js](../site/worker/openapi.js).
- **Every address on the page has to work.** [tests/test_data_page.py](../tests/test_data_page.py) asks for them all, and checks what the page says about Clumber Park.
