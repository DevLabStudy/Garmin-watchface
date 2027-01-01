# Garmin Connect IQ Store release

## Build artifacts

Set `CONNECTIQ_DEVELOPER_KEY` to the same Garmin developer key used for earlier store
releases, or pass that path to `build-store.sh`.

```bash
export CONNECTIQ_DEVELOPER_KEY="/path/to/developer_key.der"
./store/capture-screenshots.sh fenix7 venusq
./store/build-store.sh
```

The store package is written to `store/build/Garmin-watchface.iq`.

## Screenshot workflow

Run the simulator for a target:

```bash
./store/run-simulator.sh fenix7
```

In the Connect IQ simulator, use **File → Save Screen Capture** and save the image
as `store/screenshots/fenix7.png`. Repeat with `venusq` and save
`store/screenshots/venusq.png`.

## Manual Developer Portal checklist

- Confirm the app name, category, free price, and all device compatibility.
- Upload `store/build/Garmin-watchface.iq` and wait for signature and compatibility checks.
- Upload `store/screenshots/fenix7.png` and `store/screenshots/venusq.png`.
- Enter Polish and English store descriptions, release notes, support email, and website/support URL.
- Add the privacy policy URL and disclose the network and background activity used by license verification.
- Review the app permissions, screenshots, title, and icon on the preview page.
- Confirm that only intended free features are shown as available and that Pro settings/license behavior are described accurately.
- Complete the content-rating, export/compliance, and developer declarations, then submit for review.
