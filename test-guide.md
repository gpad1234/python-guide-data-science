# Local test GUI

This guide describes the Flask interface for running the project migration
checks on the local machine. Run all commands from the repository root.

## Technical specification

- **Runtime:** Flask, installed from `requirements.txt` in the project
  `.venv`.
- **Entry point:** `test_gui.py`; its HTML page is
  `templates/test_gui.html`.
- **Network scope:** the development server binds to `127.0.0.1:5000`. The
  application rejects requests whose client address is not localhost. Do not
  expose this development server to a public or shared network.
- **Notebook selection:** the page lists `.ipynb` files directly in the
  repository root. It accepts only a listed notebook that still exists there.
- **Test execution:** the GUI starts `test_migration.sh` as a subprocess; it
  does not run notebook code inside the Flask process. The runner checks the
  project Python environment, package consistency, and imports, then executes
  the selected notebook with a 120-second per-cell timeout.
- **Concurrency:** one migration test can run at a time. While it is running,
  another request to start a test is rejected.
- **Status and output:** the page polls the status endpoint once per second
  and displays the runner's output. Status is `idle`, `running`, `passed`, or
  `failed`.
- **Result records:** each GUI run writes a timestamped log to
  `test-results/`. That directory is ignored by Git; logs remain on the
  machine but are not included in commits by default. The page shows the most
  recent run for the current server process.
- **Debug mode:** disabled. Keep it disabled when using the local GUI.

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
  Notebook cells that download datasets need internet access.
- **A run is already in progress:** wait for it to finish before starting
  another. Only one run is supported at a time.

For the command-line runner and manual environment checks, see
[helper.md](helper.md).
