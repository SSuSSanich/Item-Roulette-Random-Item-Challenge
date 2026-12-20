# Publishing to Steam Workshop

DST has no working upload button inside the game itself. Use the separate Steam tool.

## One-time setup

1. In Steam, open **Library** → filter **Tools** → install **Don't Starve Mod Tools**.
2. Launch it and choose **Mod Uploader**.
3. In the top-right corner switch the game to **Don't Starve Together** (not Don't Starve).
4. Accept the Steam Subscriber Agreement, otherwise the item stays visible only to you.

## First upload

1. Click **Add**.
2. Check **Update Data**, **Update Preview Image** and **Update Details**.
3. **Update Data**: select the mod folder, the one containing `modinfo.lua`.
4. **Preview Image**: select `preview.jpg` from that folder (512×512).
5. **Name**: `Item Roulette – Random Item Challenge`.
6. **Description**: short text describing the client-side roulette and the `R` hotkey.
7. Choose a few relevant tags, then click **Publish!**.

The uploader sends **all files** in the folder. Keep build outputs and temporary files out of it.

## Updating

1. Increase `version` in `modinfo.lua`.
2. Run the validation command from the [README](../README.md#development).
3. In Mod Uploader, choose **Edit** for your item and check only **Update Data** (unless you really want to replace details/preview).
4. Click **Publish!** again.

The same version must be used for the GitHub release tag and the Workshop upload.

## Troubleshooting

On Linux the uploader log is:

```text
~/.local/share/DontStarveModUploader/ModUploader.log
```

`EResult 15` means access denied — usually the Steam Subscriber Agreement was not accepted, or Steam is not logged in with the owning account.
