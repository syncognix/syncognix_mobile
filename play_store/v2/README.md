# Syncognix 2.0 · Google Play artwork

Start with **index.html** to compare each device set. Open a screenshot for the full-size export. The gallery works locally. The Campaign and Clean folders each have eight ordered images for each device group. Use one set per slot. Google Play accepts a maximum of eight screenshots per group.

## Upload guide

| Folder | Campaign | Clean |
| --- | --- | --- |
| Phone | 1620 × 2880 | 1980 × 3520 |
| Tablet-7 | 2160 × 3840 | 1890 × 3360 |
| Tablet-10 | 3840 × 2160 | 3840 × 2160 |
| Chromebook | 3840 × 2160 | 2880 × 1620 |
| Foldable | Square, 4:3 and 10:16 | Square, 4:3 and 10:16 |
| Android-XR | 3840 × 2400 | 3840 × 2400 |

- The phone sequence moves from exploring services through project planning and support. Only the phone designs have additional headlines. The large-screen campaign uses the app's own text and separate photography. Clean provides unframed, full-screen PNGs for a UI-only presentation. The viewport and scroll extent can differ between the two versions.
- In the foldable sequence the first three images cover the square inner screen, wide inner screen and portrait outer screen. Keep those shapes represented if you reorder or reduce the set.
- The feature graphic is a separate 1024 × 500 RGB PNG. Upload it in the feature graphic field.
- The English text in listing.csv is written for the screenshot alt text fields. The CSV includes the file path, pixel dimensions, byte count and SHA-256 digest of every screenshot.
- Production message checks excluded voice, booking, saved history and instant response claims. The underlying interface still contains links for those features. Recheck service availability before publishing. Native lists and clean app views can show current catalog prices, partner marks and service copy. Check those for currency and rights before upload.
- The product views were rendered with Flutter's Android layout from mobile commit f3eb1c4 using Roboto and Material icons, at different viewport sizes. The portal uses fictional projects and tickets. The studio photos and portraits are generated artwork. The people are illustrative and do not represent customers or endorsements.
- The XR version depicts the flat Android app window. No immersive Android functionality is implied. The screenshot layouts were rendered in a Flutter test harness. They have not been device-certified or approved by Play. Confirm foldable behavior with Android's foldable hardware profiles and review the corresponding device previews before publishing.
- No Wear OS, TV or automotive interface was simulated. Those formats call for their own supported product experiences.

[Google Play preview asset guidance](https://support.google.com/googleplay/android-developer/answer/9866151?hl=en) · [Android capture profiles](https://developer.android.com/google/play/requirements/screenshots-android-cli)
