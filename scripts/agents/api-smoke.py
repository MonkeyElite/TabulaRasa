#!/usr/bin/env python3
"""Exercise the reviewed .NET startup path in an empty content root on loopback."""
import json
import os
from pathlib import Path
import re
import selectors
import shutil
import subprocess
import tempfile
import time
import urllib.request

ROOT = Path(__file__).resolve().parents[2]
DLL = ROOT / "TabulaRasa/TabulaRasa.Api/bin/Release/net10.0/TabulaRasa.Api.dll"


def smoke():
    runtime = shutil.which("dotnet")
    if not runtime or not DLL.is_file():
        raise SystemExit("Install SDK 10 and build Release before the smoke test.")
    # No launch profile, user secrets, inherited app settings, database URLs,
    # SQLCONNSTR_* aliases, startup hooks or proxy variables in the child.
    with tempfile.TemporaryDirectory() as root:
        env = {
            "PATH": os.environ["PATH"],
            "HOME": root,
            "DOTNET_ENVIRONMENT": "Isolated",
            "ASPNETCORE_ENVIRONMENT": "Isolated",
            "DOTNET_NOLOGO": "1",
            "DOTNET_CLI_TELEMETRY_OPTOUT": "1",
            "ConnectionStrings__SimulationDatabase": "",
            "Storage__ApplyMigrationsOnStartup": "false",
        }
        args = [runtime, str(DLL), "--contentRoot", root, "--urls", "http://127.0.0.1:0",
                "--ConnectionStrings:SimulationDatabase=", "--Storage:ApplyMigrationsOnStartup=false"]
        with subprocess.Popen(args, cwd=root, env=env, stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT) as api:
            try:
                output = b""
                deadline = time.monotonic() + 30
                with selectors.DefaultSelector() as selector:
                    selector.register(api.stdout, selectors.EVENT_READ)
                    while selector.select(max(0, deadline - time.monotonic())):
                        block = os.read(api.stdout.fileno(), 4096)
                        if not block or time.monotonic() >= deadline:
                            break
                        output += block
                        address = re.search(rb"Now listening on: (http://127\.0\.0\.1:[0-9]+)\s", output)
                        if address:
                            url = address[1].decode() + "/api/simulations/runs?offset=25&limit=1"
                            opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))
                            with opener.open(url, timeout=10) as response:
                                page = json.load(response)
                            # Non-durable ListRuns returns the live default session at
                            # offset 0. The durable path would respect offset 25.
                            if (page["offset"], page["total"], len(page["runs"])) != (0, 1, 1):
                                raise SystemExit("Unexpected live run page. Check storage configuration.")
                            print("PASS: loopback returned the single in-memory session, offset 0")
                            return
                raise SystemExit("Isolated API failed to listen within 30 seconds.")
            finally:
                api.terminate()
                try:
                    api.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    api.kill()


if __name__ == "__main__":
    smoke()
