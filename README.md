# RapiFlow for GitHub Actions

Runs [Arazzo](https://spec.openapis.org/arazzo/latest.html) workflows as API tests with [RapiFlow](https://flow.rapidocui.com/) (`rapidoc flow run`), in a GitHub Actions job:

- each failed workflow is an error annotation on its failed step's line in the Arazzo file, and a table of results goes to the job summary;
- `report.json` (CTRF), `junit.xml`, `run.har` and `report.html` are uploaded as an artifact, also when workflows fail;
- `report.html` is one page that shows the run with its workflow diagrams: download the artifact and open it, no server needed.

```yaml
- uses: actions/checkout@v4
- uses: rapi-doc/rapiflow-action@v1
  with:
    files: workflows/checkout.arazzo.yaml
    server: shop=${{ vars.STAGING_URL }}
  env:
    RAPIDOC_FLOW_AUTH_BEARER_AUTH: ${{ secrets.STAGING_TOKEN }}
```

Before the API is deployed, run against [RapiMock](https://mock.rapidocui.com/), started from each source's OpenAPI document:

```yaml
- uses: rapi-doc/rapiflow-action@v1
  with:
    files: workflows/checkout.arazzo.yaml
    mock: true
```

In a RapiDoc Portal folder, leave `files` out: the workflows its `rapidoc.config.yaml` lists are run, against their portal APIs.

## Inputs

| Input | Default | Meaning |
| :--- | :--- | :--- |
| `files` | | Arazzo files, separated by spaces or new lines. Empty: the workflows of the portal config in `working-directory`. |
| `workflow` | | Only these workflow ids, separated by commas or new lines. |
| `skip` | | Every workflow except these ids. |
| `inputs` | | Workflow inputs, one `key=value` per line, or a JSON object. |
| `server` | | Where each source description's API is, one `source=url` per line. |
| `mock` | `false` | `true` runs every source without a `server` against RapiMock. |
| `output-dir` | `flow-results` | Folder for the output files. |
| `args` | | More options of `rapidoc flow run`, as on the command line (`--severity SCHEMA_CHECK=warn --coverage`). |
| `working-directory` | `.` | Folder to run in. |
| `cli-version` | `^1.1.0` | The `@rapidoc/cli` version or range to run. |
| `node-version` | `22` | Node.js to set up; empty uses the runner's. |
| `upload` | `true` | Upload `output-dir` as an artifact. |
| `artifact-name` | `flow-results` | The artifact's name. |

Credentials never go in inputs: set `RAPIDOC_FLOW_AUTH_<SCHEME>` from secrets in the step's `env` (the security scheme's name in upper case, `-` as `_`). Every option of `rapidoc flow run` also has a `RAPIDOC_FLOW_*` variable, which can be set there too. Secrets are masked in every output file. See [Running in CI](https://flow.rapidocui.com/docs/ci/).

## Outputs

| Output | Meaning |
| :--- | :--- |
| `result` | `passed`, `failed` (a workflow failed) or `error` (something could not run). |
| `exit-code` | `0` passed, `1` failed, `2` wrong options, `3` could not run. |
| `report` | Path of `report.json`. |
| `html` | Path of `report.html`. |

The step fails when `result` is not `passed`, after the upload. To go on, set `continue-on-error: true` on the step and read `result`.

## Versions

`v1` follows `@rapidoc/cli` 1.x: tags `v1.x.y` are releases, and `v1` moves to the latest. `cli-version` picks the CLI that runs, so a new CLI release needs no new action release.

## License

MIT
