#!/usr/bin/env python3

from datetime import datetime
from pathlib import Path
import subprocess
import threading

from flask import Flask, abort, jsonify, redirect, render_template, request, url_for


ROOT = Path(__file__).resolve().parent
RESULTS_DIR = ROOT / "test-results"
NOTEBOOKS = sorted(path.name for path in ROOT.glob("*.ipynb"))

app = Flask(__name__)
run_lock = threading.Lock()
current_run = None


@app.before_request
def require_local_client():
    if request.remote_addr not in {"127.0.0.1", "::1"}:
        abort(403)


@app.get("/")
def index():
    return render_template("test_gui.html", notebooks=NOTEBOOKS)


@app.post("/run")
def run_test():
    global current_run

    notebook = request.form.get("notebook", "")
    if notebook not in NOTEBOOKS or not (ROOT / notebook).is_file():
        return jsonify(error="Select a notebook in this repository."), 400

    with run_lock:
        if current_run is not None and current_run["process"].poll() is None:
            return jsonify(error="A test is already running."), 409

        RESULTS_DIR.mkdir(exist_ok=True)
        timestamp = datetime.now().strftime("%Y%m%d-%H%M%S-%f")
        log_path = RESULTS_DIR / f"migration-gui-{timestamp}.log"
        relative_log_path = log_path.relative_to(ROOT)
        command = [
            str(ROOT / "test_migration.sh"),
            notebook,
            str(relative_log_path),
        ]
        try:
            process = subprocess.Popen(
                command,
                cwd=ROOT,
                stdin=subprocess.DEVNULL,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.STDOUT,
                start_new_session=True,
            )
        except OSError as error:
            return jsonify(error=f"Could not start the test runner: {error}"), 500

        current_run = {
            "process": process,
            "notebook": notebook,
            "log_path": log_path,
            "returncode": None,
        }

    return redirect(url_for("index"), code=303)


@app.get("/status")
def run_status():
    with run_lock:
        if current_run is None:
            return jsonify(status="idle", output="", log_file=None)

        process = current_run["process"]
        if current_run["returncode"] is None:
            current_run["returncode"] = process.poll()

        returncode = current_run["returncode"]
        status = "running" if returncode is None else (
            "passed" if returncode == 0 else "failed"
        )
        log_path = current_run["log_path"]
        output = log_path.read_text(errors="replace") if log_path.exists() else ""
        return jsonify(
            status=status,
            notebook=current_run["notebook"],
            log_file=str(log_path.relative_to(ROOT)),
            output=output,
            returncode=returncode,
        )


if __name__ == "__main__":
    print("Open http://127.0.0.1:5000 in your browser. Press Ctrl+C to stop.")
    app.run(host="127.0.0.1", port=5000, debug=False, use_reloader=False)
