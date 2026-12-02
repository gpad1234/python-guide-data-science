# Local test GUI

This guide describes the Flask interface for running the project migration
checks on the local machine. The interface executes notebooks as batch tests;
it is not JupyterLab and does not provide an interactive notebook editor.
Run all commands from the repository root.

## Architecture and execution flow

```text
Browser                    Flask                    Local subprocesses
GET /                 ->   Render notebook list
POST /run             ->   Start test_migration.sh -> environment checks
                            |                        -> jupyter nbconvert
GET /status           ->   Read process and log       -> notebook kernel
Display status + log  <-   JSON response
```

1. [`test_gui.py`](test_gui.py) creates the Flask app and collects sorted
   `.ipynb` filenames directly under the repository root when the app starts.
   Restart the server to pick up notebooks added or removed afterward.
2. `GET /` renders [`templates/test_gui.html`](templates/test_gui.html). The
   form selects `02_numpy_pandas.ipynb` by default if it is listed.
3. On submission, `POST /run` validates that the filename was in the
   startup list and that the file still exists. Under a process-local lock,
   Flask starts [`test_migration.sh`](test_migration.sh) with the notebook
   name and a timestamped `test-results/migration-gui-...log` path. It runs
   in a separate process session, not inside the Flask process.
4. The runner changes to the repository root and runs these checks in order:
   - Verify `.venv/bin/python` exists and its `sys.prefix` is the project
     `.venv`.
   - Run `.venv/bin/python -m pip check`.
   - Import JupyterLab, NumPy, pandas, matplotlib, seaborn, scikit-learn, and
     SciPy.
   - Execute the notebook with `.venv/bin/jupyter nbconvert --to notebook
     --execute` and `--ExecutePreprocessor.timeout=120` (seconds per cell).
     Jupyter starts a kernel to execute the cells; the kernel must be
     available in the Jupyter environment.
5. The runner reports each check and continues to the remaining checks even
   if one fails. It writes the executed notebook into a temporary directory
   and removes that directory after the command finishes; it does not
   overwrite the source notebook. Cell output is in the temporary executed
   notebook, while runner output and errors are recorded in the log.
6. After a successful start, Flask redirects the browser to `/`. The page
   fetches `/status` and displays the latest status, log path, and log text.
   It schedules another fetch after one second only while the returned status
   is `running`.

The runner exits with `0` when all checks pass, `1` when any check fails, or
`2` if the notebook is missing at the runner's initial check. These results
indicate whether the checks and notebook execution succeeded, not whether
the notebook's analytical conclusions are correct.

## HTTP interface and state

| Endpoint | Behavior |
|---|---|
| `GET /` | Render the form and status display. |
| `POST /run` | Accept form field `notebook`; return a `303` redirect on start, JSON `400` for an invalid selection, `409` if a test is running, or `500` if the subprocess cannot start. |
| `GET /status` | Return JSON with `status`, `output`, and `log_file`. For a started run it also includes `notebook` and `returncode`. |

Status is `idle` before a run, `running` while the process is active,
`passed` for exit code `0`, and `failed` for any other exit code.
`returncode` is `null` while running. The output is read from the log file
at each request; it can initially be empty. Reload the page to request status
again if it has stopped polling, for example after it displayed `idle` or a
completed run.

The lock and latest run are held in memory by one Flask process. Only one
test can run at a time through that process; this is not a cross-process
lock. Restarting the server loses its displayed run state, although existing
logs remain on disk and a previously launched test may still be running.
Logs are ignored by Git.

## Local security

The development server binds to `127.0.0.1:5000` with debug mode and the
reloader disabled. Flask rejects clients whose remote address is not
`127.0.0.1` or `::1`. The interface executes notebook code with the local
user's permissions; run only trusted notebooks. Do not expose this
development server to a public or shared network.

## Start the GUI

Create the environment if needed, then install the project requirements:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```

For an existing environment, activate it and install any newly added
requirements:

```bash
source .venv/bin/activate
python -m pip install -r requirements.txt
```

Start the app:

```bash
python test_gui.py
```

Open <http://127.0.0.1:5000> in a browser. Select a notebook and click
**Run tests**. Watch the page for progress and the final result; use the
displayed `test-results/...log` path to find the full record on disk.

Stop the Flask server with `Ctrl+C` in its terminal. A test already launched
by the GUI runs in a separate process session and may finish after the server
stops; check its log under `test-results/`.

## Results and troubleshooting

- **Page does not open:** confirm the server is running in the terminal and
  visit the exact `127.0.0.1` address above.
- **Flask import error:** activate `.venv` and run
  `python -m pip install -r requirements.txt`.
- **A check or notebook fails:** inspect the log path shown on the page.
  Notebook cells that download datasets need internet access. Check that the
  notebook's Jupyter kernel is installed and available if kernel startup fails.
- **A new notebook is missing from the list:** restart the Flask server; the
  list is collected at startup.
- **Status is not updating:** reload the page. Polling continues only while
  the last response reported `running`.
- **A run is already in progress:** wait for it to finish before starting
  another. Only one run is supported at a time.

For the command-line runner and manual environment checks, see
[helper.md](helper.md).
