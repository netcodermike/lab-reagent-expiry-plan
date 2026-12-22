# Lab Reagent Expiry Plan

Sort lab stock by expiry and surface items due within a planning window.

![Sample run from Lab Reagent Expiry Plan](docs/demo.webp)

## Run

Install PowerShell 7 or newer. Run these commands from the repository root.

```sh
pwsh -NoProfile -File app.ps1 sample.json
```

Replace `sample.json` with a JSON file following the same structure. The app prints a JSON report to standard output.

Use date-only ISO YYYY-MM-DD values. Expiry before the as-of date is past due. The due-soon window includes both the as-of date and the final day.

## Verify

Run `python check.py` with Python 3.11 or newer after the build step when applicable. The check verifies the bundled scenario and confirms that an invalid input returns an error.

## Report field `expired_units`

Stock units already past their label date, excluding items dated today.

Supply a single JSON object. A surrounding array is rejected even if it contains just one object.
