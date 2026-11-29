# Running and recording migration tests

Run the test helper from the repository root after setting up `.venv`:

```bash
./test_migration.sh
```

The helper verifies that the project virtual environment is selected, checks
installed package requirements and core imports, then executes
`02_numpy_pandas.ipynb`. It writes a timestamped log to `test-results/` and
prints each check's result. The executed notebook is temporary and is removed
after the run; the source notebook is not changed.

To execute a different notebook or choose a specific log filename:

```bash
./test_migration.sh 04_first_ml_model.ipynb test-results/ml-notebook.log
```

The notebook argument can be any notebook path relative to the repository
root. Notebooks that download data require internet access. A nonzero exit
status means one or more checks failed; inspect the printed log path for
details.

## Local Flask test page

Install the requirements, then start the local GUI:

```bash
source .venv/bin/activate
python -m pip install -r requirements.txt
python test_gui.py
```

Open <http://127.0.0.1:5000>, choose a notebook, and select **Run tests**.
The page shows live status and output; the same result is saved under
`test-results/`. The server binds to localhost only. Stop it with `Ctrl+C`.
See [test-guide.md](test-guide.md) for the GUI technical specification and
troubleshooting.

## Manual checks

For a quick environment-only check, activate `.venv` and run:

```bash
source .venv/bin/activate
which python
python --version
python -m pip check
python -c "import jupyterlab, numpy, pandas, matplotlib, seaborn, sklearn, scipy; print('Imports OK')"
```

`which python` should point to this repository's `.venv/bin/python`.
