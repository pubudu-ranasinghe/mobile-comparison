"""Prints UI test failures and screenshots into the job log, which cloud sessions can read."""
import base64, json, pathlib, subprocess, sys

look = sys.argv[1]
result = f"build/{look}.xcresult"
shots = pathlib.Path("build/shots") / look
shots.mkdir(parents=True, exist_ok=True)


def run(*args):
    return subprocess.run(args, capture_output=True, text=True).stdout


def failures(node):
    if node.get("nodeType") == "Failure Message":
        print("TEST-FAILURE", node.get("name"))
    for child in node.get("children", []):
        failures(child)


tests = run("xcrun", "xcresulttool", "get", "test-results", "tests", "--path", result)
for node in json.loads(tests or "{}").get("testNodes", []):
    failures(node)

run("xcrun", "xcresulttool", "export", "attachments", "--path", result,
    "--output-path", str(shots))
manifest = shots / "manifest.json"
for test in json.loads(manifest.read_text()) if manifest.exists() else []:
    for item in test.get("attachments", []):
        name = item.get("suggestedHumanReadableName", "")
        source = shots / item["exportedFileName"]
        if source.suffix.lower() not in (".png", ".jpg", ".jpeg", ".heic"):
            continue
        small = shots / (source.stem + "-small.jpg")
        run("sips", "-Z", "900", "-s", "format", "jpeg", "-s", "formatOptions", "70",
            str(source), "--out", str(small))
        print(f"SCREENSHOT {look} {name}")
        encoded = base64.b64encode(small.read_bytes()).decode()
        for i in range(0, len(encoded), 2000):
            print("B64", encoded[i:i + 2000])
        print("END-SCREENSHOT")
